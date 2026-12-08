@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "MANIFEST=%USERPROFILE%\.amf\manifest.txt"
if not exist "%MANIFEST%" (
  echo ERROR: AMF installation manifest not found.
  exit /b 1
)
choice /c YN /n /m "Uninstall AMF and remove unchanged managed files? [Y/N] "
if errorlevel 2 exit /b 0
for /f "usebackq tokens=1,* delims=|" %%A in ("%MANIFEST%") do (
  if /i not "%%A"=="AMF-MANIFEST-V1" (
    set "TARGET=%%A"
    set "EXPECTED=%%B"
    if exist "!TARGET!" (
      call :get_hash "!TARGET!"
      if errorlevel 1 set "HASH="
      if /i "!HASH!"=="!EXPECTED!" (
        del /f /q "!TARGET!" >nul
        echo [REMOVED] !TARGET!
      ) else (
        echo [PRESERVED] Modified file: !TARGET!
      )
    )
  )
)
del /f /q "%MANIFEST%" 2>nul
del /f /q "%USERPROFILE%\.amf\installed.flag" 2>nul
del /f /q "%USERPROFILE%\.amf\version.txt" 2>nul
echo AMF framework assets uninstalled.
echo Management commands and the PATH entry are retained at "%USERPROFILE%\.amf\bin".
echo Remove that directory from your user PATH manually only if you no longer need the AMF CLI.
exit /b 0

:get_hash
set "HASH="
set "AMF_HASH_FILE=%~1"
for /f "usebackq delims=" %%H in (`powershell.exe -NoLogo -NoProfile -NonInteractive -Command "(Get-FileHash -LiteralPath $env:AMF_HASH_FILE -Algorithm SHA256).Hash" 2^>nul`) do set "HASH=%%H"
if not defined HASH exit /b 1
if "!HASH:~63,1!"=="" exit /b 1
if not "!HASH:~64,1!"=="" exit /b 1
exit /b 0
