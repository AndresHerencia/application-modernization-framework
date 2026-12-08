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
  if /i not "%%A"=="AMF-MANIFEST-V1" (
    set /a TOTAL+=1
    set "TARGET=%%A"
    set "EXPECTED=%%B"
    if not exist "!TARGET!" (
      echo [MISSING] !TARGET!
      set /a FAILED+=1
    ) else (
      call :get_hash "!TARGET!"
      if errorlevel 1 set "HASH="
      if /i "!HASH!"=="!EXPECTED!" (
        echo [OK] !TARGET!
      ) else (
        echo [MODIFIED] !TARGET!
        set /a FAILED+=1
      )
    )
  )
)
if !TOTAL! equ 0 (
  echo ERROR: Installation manifest contains no managed files.
  exit /b 1
)
if !FAILED! gtr 0 (
  echo AMF validation failed: !FAILED! of !TOTAL! files have issues.
  exit /b 1
)
echo AMF validation successful: !TOTAL! managed files verified.
echo Version:
type "%USERPROFILE%\.amf\version.txt"
exit /b 0

:get_hash
set "HASH="
set "AMF_HASH_FILE=%~1"
for /f "usebackq delims=" %%H in (`powershell.exe -NoLogo -NoProfile -NonInteractive -Command "(Get-FileHash -LiteralPath $env:AMF_HASH_FILE -Algorithm SHA256).Hash" 2^>nul`) do set "HASH=%%H"
if not defined HASH exit /b 1
if "!HASH:~63,1!"=="" exit /b 1
if not "!HASH:~64,1!"=="" exit /b 1
exit /b 0
