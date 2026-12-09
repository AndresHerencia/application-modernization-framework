@echo off
setlocal
set "AMF_PROFILE=%USERPROFILE%"
if defined AMF_ROOT set "AMF_PROFILE=%AMF_ROOT%"
set "AMF_SCRIPT=%AMF_PROFILE%\.amf\bin\lifecycle.ps1"
if "%~1"=="" goto :usage
if /i "%~1"=="version" (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& { & $env:AMF_SCRIPT -Action Version }"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="validate" (
  call "%AMF_PROFILE%\.amf\bin\validate.cmd"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="doctor" (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& { & $env:AMF_SCRIPT -Action Doctor }"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="update" (
  call "%AMF_PROFILE%\.amf\bin\update.cmd"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="uninstall" (
  call "%AMF_PROFILE%\.amf\bin\uninstall.cmd"
  exit /b %ERRORLEVEL%
)
:usage
echo AMF commands: version, validate, doctor, update, uninstall
exit /b 2
