# toolbox/vscode/tool.ps1
@{
    Kind        = 'image'
    Flag        = 'code'
    Category    = 'Text Editors'
    Description = 'open sourced MS Codium'

    Image       = 'toolbox_vscode'
    Ports       = @('8080:8080')
    Volumes     = @(
        'vscode-workspace:/home/developer/workspace'
        'vscode-data:/home/developer/.local/share/code-server'
    )
}