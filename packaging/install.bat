@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
if errorlevel 1 (
  echo.
  echo Could not create the Audio Transcriber desktop shortcut.
  pause
  exit /b 1
)
endlocal
