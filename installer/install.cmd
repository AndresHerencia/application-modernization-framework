@echo off
setlocal
if "%~1"=="" (
  echo Usage: install.cmd ^<extracted-package-directory^> [root-override] [skip-path]
  exit /b 2
)
if not "%~2"=="" (
  if /i "%~3"=="true" (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1" -RootOverride "%~2" -SkipPath
  ) else if /i "%~3"=="1" (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1" -RootOverride "%~2" -SkipPath
  ) else (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1" -RootOverride "%~2"
  )
) else (
  if /i "%~3"=="true" (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1" -SkipPath
  ) else if /i "%~3"=="1" (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1" -SkipPath
  ) else (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0lifecycle.ps1" -Action Install -Package "%~1"
  )
)
exit /b %ERRORLEVEL%
