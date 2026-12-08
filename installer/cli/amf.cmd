@echo off
setlocal
if "%~1"=="" goto :usage
if /i "%~1"=="version" (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.amf\bin\lifecycle.ps1" -Action Version
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="validate" (
  call "%USERPROFILE%\.amf\bin\validate.cmd"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="doctor" (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.amf\bin\lifecycle.ps1" -Action Doctor
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="update" (
  call "%USERPROFILE%\.amf\bin\update.cmd"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="uninstall" (
  call "%USERPROFILE%\.amf\bin\uninstall.cmd"
  exit /b %ERRORLEVEL%
)
:usage
echo AMF commands: version, validate, doctor, update, uninstall
exit /b 2
