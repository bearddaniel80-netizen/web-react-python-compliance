# toolbox/sublime/tool.ps1
@{
    Kind        = 'image'
    Category    = 'Text Editors'
    Description = 'text browser'

    Image       = 'toolbox_sublime'
    Ports       = @('6080:6080')
    Volumes     = @(
        'sublime-workspace:/home/developer/workspace'
        'sublime-config:/home/developer/.config/sublime-text'
    )
}