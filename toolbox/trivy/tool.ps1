# toolbox/trivy/tool.ps1
@{
    Kind        = 'custom'
    Category    = 'Security Scan'
    Description = 'start security analysis; LITE.'

    Action      = {
        param($t)

        # Image name = first line of README.md with the leading "# " removed
        $imgName = ((Get-Content ./README.md -TotalCount 1) -replace '^#\s*', '').Trim()
        if (-not $imgName) { throw "README.md has no title line to use as the image name" }

        Invoke-Docker compose --env-file common.env up -d

        Invoke-Docker run --rm `
            -v /var/run/docker.sock:/var/run/docker.sock `
            -v "$((Get-Location).Path):/out" `
            aquasec/trivy:latest image `
            --format template --template '@contrib/html.tpl' `
            -o /out/report.html "${imgName}:latest"

        Write-Host "Report written to $((Get-Location).Path)/report.html"
    }
}