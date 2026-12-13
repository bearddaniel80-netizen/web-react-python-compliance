# toolbox/playwright/tool.ps1
@{
    Kind        = 'compose'
    Category    = 'Test'
    Description = 'start api test automation.'

    Archives    = @('tests.tar.gz')
    IncludeRoot = $true
}