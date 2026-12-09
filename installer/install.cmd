@echo off
setlocal
if "%~1"=="" (
  echo Usage: install.cmd ^<extracted-package-directory^> [root-override] [skip-path]
  exit /b 2
)
set "AMF_SCRIPT=%~dp0lifecycle.ps1"
set "AMF_PACKAGE=%~1"
if not "%~2"=="" set "AMF_ROOT=%~2"
if /i "%~3"=="true" (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& { & $env:AMF_SCRIPT -Action Install -Package $env:AMF_PACKAGE -RootOverride $env:AMF_ROOT -SkipPath }"
) else if /i "%~3"=="1" (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& { & $env:AMF_SCRIPT -Action Install -Package $env:AMF_PACKAGE -RootOverride $env:AMF_ROOT -SkipPath }"
) else (
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& { & $env:AMF_SCRIPT -Action Install -Package $env:AMF_PACKAGE -RootOverride $env:AMF_ROOT }"
)
exit /b %ERRORLEVEL%
