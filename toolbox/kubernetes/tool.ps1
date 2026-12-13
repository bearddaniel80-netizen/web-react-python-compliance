# toolbox/kubernetes/tool.ps1
@{
    Kind        = 'custom'
    Flag        = 'k8'
    Category    = ''
    Description = 'start as kubernetes cluster.'

    Action      = {
        param($t)

        foreach ($cmd in 'kubectl', 'helm') {
            if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
                Write-Host "$cmd not installed"
                Write-Host "Install $cmd to continue"
                exit 1
            }
        }

        kubectl version --client | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Kubernetes not installed"
            Write-Host "Install kubernetes to continue"
            exit 1
        }

        # Read a secret file; escape commas so helm --set doesn't split the value
        function Get-Secret([string]$Name) {
            (Get-Content "secrets/$Name" -Raw).Trim() -replace ',', '\,'
        }

        helm install myapp "./$($t.Dir)" `
            --set minio.bucket=uploads `
            --set "secrets.fastapiInternalKey=$(Get-Secret 'fastapi_internal_key.txt')" `
            --set "secrets.minioAppUser=$(Get-Secret 'minio_app_user.txt')" `
            --set "secrets.minioAppPassword=$(Get-Secret 'minio_app_password.txt')" `
            --set "secrets.minioRootUser=$(Get-Secret 'minio_root_user.txt')" `
            --set "secrets.minioRootPassword=$(Get-Secret 'minio_root_password.txt')"

        if ($LASTEXITCODE -ne 0) { throw "helm install failed (exit $LASTEXITCODE)" }
    }
}