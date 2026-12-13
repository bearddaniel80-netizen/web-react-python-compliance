# toolbox/vscode/tool.ps1
@{
    Kind        = 'image'
    Flag        = 'pycharm'
    Category    = 'IDE'
    Description = 'Jet Brains Python IDE'

    Image       = 'toolbox_pycharm'
    Ports       = @('6080:6080')
    Volumes     = @(
        'pycharm_home:/home/developer'
    )
}