# toolbox/podman/tool.ps1
@{
    Kind        = 'custom'
    Category    = ''
    Description = 'start with docker alternative.'

    Action      = {
        param($t)

        $image = 'toolbox_podman'
        $repo  = (Get-Location).Path

        Invoke-Docker build -t $image $t.Dir
        Invoke-Docker run --rm --network host -p 80:8080 -v "${repo}:/app" $image   # quay.io/podman/stable
    }
}