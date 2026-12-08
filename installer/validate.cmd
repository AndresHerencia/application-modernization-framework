@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "MANIFEST=%USERPROFILE%\.amf\manifest.txt"
if not exist "%MANIFEST%" (
  echo ERROR: AMF installation manifest not found.
  exit /b 1
)
set /a TOTAL=0
set /a FAILED=0
for /f "usebackq tokens=1,* delims=|" %%A in ("%MANIFEST%") do (
  set /a TOTAL+=1
  set "TARGET=%%A"
  set "EXPECTED=%%B"
  if not exist "!TARGET!" (
    echo [MISSING] !TARGET!
    set /a FAILED+=1
  ) else (
    set "ACTUAL="
    for /f "tokens=*" %%H in ('certutil -hashfile "!TARGET!" SHA256 ^| findstr /r /i "^[0-9a-f][0-9a-f ]*$"') do set "ACTUAL=%%H"
    set "ACTUAL=!ACTUAL: =!"
    if /i "!ACTUAL!"=="!EXPECTED!" (
      echo [OK] !TARGET!
    ) else (
      echo [MODIFIED] !TARGET!
      set /a FAILED+=1
    )
  )
)
if !FAILED! gtr 0 (
  echo AMF validation failed: !FAILED! of !TOTAL! files have issues.
  exit /b 1
)
echo AMF validation successful: !TOTAL! managed files verified.
type "%USERPROFILE%\.amf\version.txt"
exit /b 0
