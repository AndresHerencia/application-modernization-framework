@echo off
setlocal
if "%~1"=="" (
  echo Usage: install.cmd ^<extracted-package-directory^> [root-override] [skip-path]
  exit /b 2
)
set "ARGS=-Action Install -Package "%~1""
if not "%~2"=="" set "ARGS=%ARGS% -RootOverride "%~2""
if /i "%~3"=="true" set "ARGS=%ARGS% -SkipPath"
if /i "%~3"=="1" set "ARGS=%ARGS% -SkipPath"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" %ARGS%
exit /b %ERRORLEVEL%
