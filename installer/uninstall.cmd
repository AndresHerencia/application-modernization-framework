@echo off
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Uninstall
exit /b %ERRORLEVEL%
