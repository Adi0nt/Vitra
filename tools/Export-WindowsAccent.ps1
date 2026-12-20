# Run with Windows PowerShell 5.1. Emits a Luau table without changing Windows settings.
$ErrorActionPreference = 'Stop'
$null = [Windows.UI.ViewManagement.UISettings, Windows.UI.ViewManagement, ContentType=WindowsRuntime]
$settings = [Windows.UI.ViewManagement.UISettings]::new()
'return table.freeze({'
foreach ($key in 'AccentDark3','AccentDark2','AccentDark1','Accent','AccentLight1','AccentLight2','AccentLight3') {
    $color = $settings.GetColorValue($key)
    '    {0} = Color3.fromRGB({1}, {2}, {3}),' -f $key, $color.R, $color.G, $color.B
}
'})'
