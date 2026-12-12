$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $projectRoot
try {
    $python = Join-Path $projectRoot '.venv\Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $python)) {
        $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if (-not $pythonCommand) {
            throw 'Python 3.12 was not found. Follow the build steps in README.md first.'
        }
        $python = $pythonCommand.Source
    }

    & $python -c 'import sys, tkinter; print("Using Python", sys.version.split()[0])'
    if ($LASTEXITCODE -ne 0) {
        throw 'The selected Python needs to include Tcl/Tk. See the Python 3.12 build instructions in README.md.'
    }

    $arguments = @(
        '--noconfirm', '--clean', '--windowed', '--onefile',
        '--name', 'Windows Audio Transcriber',
        '--icon', 'assets\audio_transcriber.ico',
        '--hidden-import', 'tkinter',
        '--collect-all', 'tkinterdnd2',
        '--collect-data', 'faster_whisper',
        '--distpath', 'dist',
        '--workpath', 'build',
        '--specpath', 'build'
    )

    # Some managed Python builds add a local certificate deny-list to ssl.py.
    # Bundle it only when that customized runtime is the one doing the build.
    $sslModule = (& $python -c 'import ssl; print(ssl.__file__)' | Select-Object -First 1).Trim()
    $sslDenyList = Join-Path (Split-Path -Parent $sslModule) 'codex-rejected-cas.pem'
    if (Test-Path -LiteralPath $sslDenyList) {
        $arguments += @(
            '--runtime-hook', 'packaging\ssl_runtime_hook.py',
            '--add-data', "$sslDenyList;."
        )
    }

    & $python -m PyInstaller @arguments 'app.py'
    if ($LASTEXITCODE -ne 0) {
        throw 'PyInstaller failed to build the portable executable.'
    }

    Write-Host 'Built dist\Windows Audio Transcriber.exe'
}
finally {
    Pop-Location
}
