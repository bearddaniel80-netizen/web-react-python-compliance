# toolbox/eclipse/tool.ps1
@{
    Kind        = 'custom'
    Category    = 'IDE'
    Description = 'java IDE.'

    Action      = {
        param($t)

        $image = 'toolbox_eclipse'

        if (-not (Test-Path "$($t.Dir)/Dockerfile")) {
            throw "Missing $($t.Dir)/Dockerfile"
        }

        Invoke-Docker build -t $image $t.Dir
        Invoke-Docker run --rm -it `
            -p 127.0.0.1:6080:6080 `
            -v eclipse-workspace:/home/developer/workspace `
            -v eclipse-config:/home/developer/.eclipse `
            $image

        Write-Host "Eclipse is running at http://localhost:6080"
    }
}