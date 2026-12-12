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

    & $python -c 'import sys, tkinter; print("Using Python", sys.version.split()[0])'
    if ($LASTEXITCODE -ne 0) {
        throw 'The selected Python needs to include Tcl/Tk. See the Python 3.12 build instructions in README.md.'
    }

    $arguments = @(
        '--noconfirm', '--clean', '--windowed', '--onefile',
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

    Write-Host 'Built dist\Windows Audio Transcriber.exe'
}
finally {
    Pop-Location
}
