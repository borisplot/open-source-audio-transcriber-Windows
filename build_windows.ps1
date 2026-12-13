param(
    [string]$PythonPath
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $projectRoot
try {
    $python = $PythonPath
    if ($python) {
        if (-not (Test-Path -LiteralPath $python)) {
            throw "Python was not found at: $python"
        }
    } else {
        $python = Join-Path $projectRoot '.venv\Scripts\python.exe'
    }
    if (-not $PythonPath -and -not (Test-Path -LiteralPath $python)) {
        $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if (-not $pythonCommand) {
            throw 'Python 3.12 was not found. Follow the build steps in README.md first.'
        }
        $python = $pythonCommand.Source
    }

    $iconPath = Join-Path $projectRoot 'assets\audio_transcriber.ico'
    $distPath = Join-Path $projectRoot 'dist'
    $workPath = Join-Path $projectRoot 'build'
    $appPath = Join-Path $projectRoot 'app.py'

    # Keep this snippet free of nested quotes: Windows PowerShell 5.1 can
    # strip embedded quotes when constructing arguments for native programs.
    & $python -c 'import sys, tkinter; print(sys.version)'
    if ($LASTEXITCODE -ne 0) {
        throw 'The selected Python needs to include Tcl/Tk. See the Python 3.12 build instructions in README.md.'
    }

    $arguments = @(
        '--noconfirm', '--clean', '--windowed', '--onedir',
        '--name', 'Windows Audio Transcriber',
        '--icon', $iconPath,
        '--hidden-import', 'tkinter',
        '--collect-all', 'tkinterdnd2',
        '--collect-data', 'faster_whisper',
        '--distpath', $distPath,
        '--workpath', $workPath,
        '--specpath', $workPath
    )

    # Some managed Python builds add a local certificate deny-list to ssl.py.
    # Bundle it only when that customized runtime is the one doing the build.
    $sslModule = (& $python -c 'import ssl; print(ssl.__file__)' | Select-Object -First 1).Trim()
    $sslDenyList = Join-Path (Split-Path -Parent $sslModule) 'codex-rejected-cas.pem'
    if (Test-Path -LiteralPath $sslDenyList) {
        $arguments += @(
            '--runtime-hook', (Join-Path $projectRoot 'packaging\ssl_runtime_hook.py'),
            '--add-data', "$sslDenyList;."
        )
    }

    & $python -m PyInstaller @arguments $appPath
    if ($LASTEXITCODE -ne 0) {
        throw 'PyInstaller failed to build the portable executable.'
    }

    $packagePath = Join-Path $distPath 'Windows Audio Transcriber'
    Copy-Item (Join-Path $projectRoot 'README.md') (Join-Path $packagePath 'README.txt') -Force
    foreach ($folderName in @('logs', 'model_cache', 'temp')) {
        $runtimeFolder = Join-Path $packagePath $folderName
        New-Item -ItemType Directory -Path $runtimeFolder -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $runtimeFolder '.keep') -Value 'Runtime files are stored in this folder.' -Encoding ascii
    }

    $zipPath = Join-Path $distPath 'Windows-Audio-Transcriber-Portable.zip'
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Compress-Archive -Path (Join-Path $packagePath '*') -DestinationPath $zipPath -CompressionLevel Optimal

    Write-Host 'Built portable folder: dist\Windows Audio Transcriber'
    Write-Host 'Built portable ZIP: dist\Windows-Audio-Transcriber-Portable.zip'
}
finally {
    Pop-Location
}
