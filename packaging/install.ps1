$ErrorActionPreference = 'Stop'
$appFolder = Split-Path -Parent $MyInvocation.MyCommand.Path
$appExe = Join-Path $appFolder 'Windows Audio Transcriber.exe'
if (-not (Test-Path -LiteralPath $appExe)) {
    throw "Application executable not found: $appExe`nExtract the complete ZIP before running install.bat."
}

$desktop = [Environment]::GetFolderPath('DesktopDirectory')
$shortcutPath = Join-Path $desktop 'Audio Transcriber.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $appExe
$shortcut.WorkingDirectory = $appFolder
$shortcut.Description = 'Audio Transcriber'
$shortcut.IconLocation = "$appExe,0"
$shortcut.Save()
Write-Host "Created desktop shortcut: $shortcutPath"
