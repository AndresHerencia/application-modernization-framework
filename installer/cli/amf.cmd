@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.amf\bin\amf.ps1" %*
exit /b %ERRORLEVEL%
