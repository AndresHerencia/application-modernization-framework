@echo off
setlocal
set "AMF_SCRIPT=%~dp0lifecycle.ps1"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& { & $env:AMF_SCRIPT -Action Uninstall }"
exit /b %ERRORLEVEL%
