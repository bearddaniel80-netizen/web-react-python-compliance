# toolbox/loki/tool.ps1
@{
    Kind        = 'custom'
    Category    = 'Log analysis'
    Description = 'start log analysis; LITE.'

    Action      = {
        param($t)

        # Install the logging driver only if it isn't already present
        $installed = docker plugin ls --format '{{.Name}}' | Where-Object { $_ -like 'loki*' }
        if (-not $installed) {
            docker plugin install grafana/loki-docker-driver:latest --alias loki --grant-all-permissions
            if ($LASTEXITCODE -ne 0) { throw "Failed to install the loki docker driver" }
        }

        Invoke-Docker compose --env-file common.env -f "$($t.Dir)/docker-compose.yml" up
    }
}