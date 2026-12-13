# toolbox/swarm/tool.ps1
@{
    Kind        = 'custom'
    Category    = ''
    Description = 'start with docker swarm.'

    Action      = {
        param($t)

        $rollingUpdate = '1.0'
        $services      = 'caddy', 'bff', 'fastapi', 'frontend'
        $env:ROLLING_UPDATE = $rollingUpdate   # placeholder: rename to whatever your compose file interpolates

        # Swarm mode must already be active
        $state = docker info --format '{{.Swarm.LocalNodeState}}'
        if ($state -ne 'active') {
            throw "This node isn't part of a swarm (state: $state). Run 'docker swarm init' first."
        }

        # Registry: volume create is idempotent, service create is not
        Invoke-Docker volume create registry_data

        docker service inspect registry *> $null
        if ($LASTEXITCODE -ne 0) {
            Invoke-Docker service create `
                --name registry `
                --constraint 'node.role==manager' `
                --publish published=5000,target=5000 `
                --mount type=volume,source=registry_data,target=/var/lib/registry `
                registry:2
        }

        # Wait for the registry to answer before pushing
        $ready = $false
        for ($i = 0; $i -lt 30 -and -not $ready; $i++) {
            try {
                Invoke-WebRequest http://localhost:5000/v2/ -UseBasicParsing -TimeoutSec 2 | Out-Null
                $ready = $true
            }
            catch { Start-Sleep -Seconds 2 }
        }
        if (-not $ready) { throw "Registry at localhost:5000 didn't become ready" }

        # Build and push each image
        foreach ($svc in $services) {
            $tag = "localhost:5000/myapp/${svc}:$rollingUpdate"
            Invoke-Docker build --target runtime -t $tag "./$svc"
            Invoke-Docker push $tag
        }

        # `docker stack deploy` doesn't read env files, so load them into this process
        Import-EnvFile ./common.env
        Invoke-Docker stack deploy -c docker-compose.yml mystack
    }
}