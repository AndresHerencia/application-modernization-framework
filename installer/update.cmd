@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Update
exit /b %ERRORLEVEL%
