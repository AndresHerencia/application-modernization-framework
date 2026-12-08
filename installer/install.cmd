@echo off
setlocal
if "%~1"=="" (
  echo Usage: install.cmd ^<extracted-package-directory^>
  exit /b 2
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1"
exit /b %ERRORLEVEL%
