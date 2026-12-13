#Requires -Version 7.0
<#
  main.ps1 - manifest-driven launcher.

  Tools are discovered at startup from:
    toolbox/<folder>/tool.psd1   (pure data; Kind = compose|image|desktop|linuxvm|winvm|macvm)
    toolbox/<folder>/tool.ps1    (returns a hashtable; Kind = 'custom' with an Action scriptblock)

  Adding or removing a tool = adding or deleting its folder. This file never names a tool.
#>

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot          # all manifest paths are relative to the repo root
$Here = (Get-Location).Path

# ---------------------------------------------------------------------------
# Helpers (available to every runner and every custom tool.ps1)
# ---------------------------------------------------------------------------

function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) { throw "docker $($args -join ' ') failed (exit $LASTEXITCODE)" }
}

function Import-EnvFile {
    param([string]$Path)
    Get-Content $Path | ForEach-Object {
        $line = $_.Trim()
        if ($line -eq '' -or $line.StartsWith('#')) { return }
        if ($line -match '^(?:export\s+)?([^=\s]+)\s*=\s*(.*)$') {
            $value = $Matches[2].Trim()
            if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
            Set-Item -Path "Env:$($Matches[1])" -Value $value
        }
    }
}

function Test-DockerCompose {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        Write-Host "Docker not installed`nInstall docker to continue"; exit 1
    }
    $out = docker compose version 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $out) {
        Write-Host "Docker compose not installed`nInstall docker compose to continue"; exit 1
    }
}

function Expand-ToolArchive {
    param([string]$ToolPath, [string]$CompressedFile)
    if (Test-Path $CompressedFile) {
        if (-not (Get-Command tar -ErrorAction SilentlyContinue)) {
            Write-Host "Tarball not installed`nInstall tarball to continue"; exit 1
        }
        tar -xzvf $CompressedFile -C $ToolPath
    }
}

# ---------------------------------------------------------------------------
# Strategy: per-OS display handling for GUI containers
# ---------------------------------------------------------------------------

$OsKey = if ($IsMacOS) { 'mac' } elseif ($IsWindows) { 'windows' } else { 'linux' }

$DisplayStrategy = @{
    mac = @{
        Prepare = {
            defaults write org.xquartz.X11 enable_iglx -bool true
            open -a XQuartz
            Start-Sleep -Seconds 2
            $env:DISPLAY = ':0'
            & /opt/X11/bin/xhost +localhost
            Start-Job { Start-Sleep 3; osascript -e 'tell application "XQuartz" to activate' } | Out-Null
        }
        RunArgs = { param($img)
            @('run', '--rm', '--privileged', '--shm-size=512m', '--user', "$(id -u):$(id -g)",
              '-w', '/app', '-e', 'DISPLAY=host.docker.internal:0', '-v', "${Here}:/app", $img) }
    }
    windows = @{
        Prepare = { Write-Host "Make sure an X server (VcXsrv, X410, ...) is running with access control disabled." }
        RunArgs = { param($img)
            @('run', '--rm', '--privileged', '--shm-size=512m',
              '-w', '/app', '-e', 'DISPLAY=host.docker.internal:0', '-v', "${Here}:/app", $img) }
    }
    linux = @{
        Prepare = { }
        RunArgs = { param($img)
            @('run', '--rm', '-w', '/app', '-e', "DISPLAY=$env:DISPLAY",
              '-v', '/tmp/.X11-unix:/tmp/.X11-unix', '-v', "${Here}:/app", $img) }
    }
}

function Start-DockerAsDesktop {
    param([string]$Dir, [string]$Image)
    & $DisplayStrategy[$OsKey].Prepare
    Invoke-Docker build -t $Image $Dir
    $runArgs = & $DisplayStrategy[$OsKey].RunArgs $Image
    Invoke-Docker @runArgs
}

function Start-Vm {
    param([string]$Image, [string[]]$EnvArgs, [string]$StorageDir)
    Write-Host "WARNING this could take up to 10 min"
    Invoke-Docker run -it --rm --name $StorageDir @EnvArgs -p 8006:8006 `
        --device=/dev/kvm --device=/dev/net/tun --cap-add NET_ADMIN `
        -v "${Here}/${StorageDir}:/storage" --stop-timeout 120 $Image
}

# ---------------------------------------------------------------------------
# Runners: one per manifest Kind (template method)
# ---------------------------------------------------------------------------

$Runners = @{
    compose = { param($t)
        foreach ($a in @($t.Archives)) { if ($a) { Expand-ToolArchive $t.Dir "$($t.Dir)/$a" } }
        $files = @()
        if ($t.IncludeRoot) { $files += '-f', 'docker-compose.yml' }
        $files += '-f', "$($t.Dir)/docker-compose.yml"
        $up = @('up'); if ($t.Detached) { $up += '-d' }
        $envArgs = if ($t.NoEnvFile) { @() } else { @('--env-file', 'common.env') }
        Invoke-Docker compose @envArgs @files @up
    }
    image = { param($t)
        Invoke-Docker build -t $t.Image $t.Dir
        $opts = @()
        foreach ($p in @($t.Ports))   { $opts += '-p', "127.0.0.1:$p" }
        foreach ($v in @($t.Volumes)) { $opts += '-v', $v }
        Invoke-Docker run --rm -it @opts $t.Image
    }
    desktop = { param($t)
        Start-DockerAsDesktop -Dir $t.Dir -Image $t.Image
        if ($t.ExitAfter) { exit 0 }
    }
    linuxvm = { param($t) Start-Vm 'docker.io/qemux/qemu'    @('-e', "BOOT=$($t.Os)")     'qemu' }
    winvm   = { param($t) Start-Vm 'docker.io/dockurr/windows' @('-e', "VERSION=$($t.Os)") 'windows' }
    macvm   = { param($t) Start-Vm 'docker.io/dockurr/macos'  @('-e', "VERSION=$($t.Os)") 'macos' }
    custom  = { param($t) & $t.Action $t }
}

# ---------------------------------------------------------------------------
# Registry: discover tools from toolbox/*/tool.psd1 | tool.ps1
# ---------------------------------------------------------------------------

function Get-ToolRegistry {
    $registry = [ordered]@{}
    if (-not (Test-Path toolbox)) { return $registry }

    foreach ($folder in Get-ChildItem toolbox -Directory | Sort-Object Name) {
        $psd1 = Join-Path $folder.FullName 'tool.psd1'
        $ps1  = Join-Path $folder.FullName 'tool.ps1'

        try {
            if     (Test-Path $psd1) { $def = Import-PowerShellDataFile $psd1 }
            elseif (Test-Path $ps1)  { $def = & $ps1 }
            else                     { continue }
        }
        catch { Write-Warning "Skipping $($folder.Name): $($_.Exception.Message)"; continue }

        $def.Dir      = "toolbox/$($folder.Name)"
        $def.Flag     = $def.Flag     ?? $folder.Name
        $def.Category = $def.Category ?? 'Other'

        if (-not $Runners.ContainsKey($def.Kind)) {
            Write-Warning "Skipping $($folder.Name): unknown Kind '$($def.Kind)'"; continue
        }
        if ($registry.Contains($def.Flag)) {
            Write-Warning "Skipping $($folder.Name): flag -$($def.Flag) already registered"; continue
        }
        $registry[$def.Flag] = $def
    }
    $registry
}

$Tools = Get-ToolRegistry

# ---------------------------------------------------------------------------
# Usage (generated from the registry)
# ---------------------------------------------------------------------------

function Show-Usage {
    Write-Host ""
    Write-Host "Usage:"
    Write-Host ""
    Write-Host "-d: tear down."
    Write-Host "-h: Display this help and exit."

    foreach ($group in $Tools.Values | Group-Object Category | Sort-Object Name) {
        Write-Host ""
        Write-Host $group.Name
        foreach ($t in $group.Group | Sort-Object Flag) {
            Write-Host "-$($t.Flag): $($t.Description)"
        }
    }
    Write-Host ""
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

if ($args -contains '-h' -or $args -contains '--help') { Show-Usage; exit 0 }

Test-DockerCompose

docker compose down

$containers = docker ps -aq
if ($containers) { docker rm -f $containers }

docker volume prune
docker system prune

# Pass 1: tool flags, run in the order given
$remaining = @()
foreach ($arg in $args) {
    $name = $arg -replace '^--?', ''
    if ($arg -match '^--?\w' -and $Tools.Contains($name)) {
        $tool = $Tools[$name]
        & $Runners[$tool.Kind] $tool
    }
    else { $remaining += $arg }
}

# Pass 2: built-in options and unknown-flag warnings
foreach ($arg in $remaining) {
    switch -CaseSensitive ($arg) {
        '-d'    { docker compose down }
        default { if ($arg -match '^--?\w') { Write-Warning "Unknown tool: $arg (see -h)" } }
    }
}