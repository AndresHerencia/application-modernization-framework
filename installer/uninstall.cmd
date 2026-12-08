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
  set "TARGET=%%A"
  set "EXPECTED=%%B"
  if exist "!TARGET!" (
    set "ACTUAL="
    for /f "tokens=*" %%H in ('certutil -hashfile "!TARGET!" SHA256 ^| findstr /r /i "^[0-9a-f][0-9a-f ]*$"') do set "ACTUAL=%%H"
    set "ACTUAL=!ACTUAL: =!"
    if /i "!ACTUAL!"=="!EXPECTED!" (
      del /f /q "!TARGET!" >nul
      echo [REMOVED] !TARGET!
    ) else (
      echo [PRESERVED] Modified file: !TARGET!
    )
  )
)
del /f /q "%MANIFEST%" 2>nul
del /f /q "%USERPROFILE%\.amf\installed.flag" 2>nul
echo AMF framework assets uninstalled.
echo The CLI and PATH entry are retained; remove "%USERPROFILE%\.amf\bin" from PATH if no longer needed.
exit /b 0
