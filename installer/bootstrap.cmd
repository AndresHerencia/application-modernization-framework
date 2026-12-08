@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "REPO=AndresHerencia/application-modernization-framework"
set "BASE=https://github.com/%REPO%/releases/latest/download"
set "WORK=%TEMP%\amf-bootstrap-%RANDOM%-%RANDOM%"
set "PACKAGE=%WORK%\application-modernization-framework.zip"
set "CHECKSUM=%WORK%\application-modernization-framework.zip.sha256"

echo.
echo Application Modernization Framework - Installer
echo -----------------------------------------------

for %%T in (curl.exe tar.exe powershell.exe) do (
  where %%T >nul 2>&1
  if errorlevel 1 (
    echo ERROR: Required Windows utility %%T was not found.
    exit /b 1
  )
)

mkdir "%WORK%" >nul 2>&1
if errorlevel 1 (
  echo ERROR: Cannot create temporary work directory.
  exit /b 1
)

echo [1/4] Downloading the latest stable release...
curl.exe -fLsS --retry 3 --retry-delay 2 "%BASE%/application-modernization-framework.zip" -o "%PACKAGE%"
if errorlevel 1 goto :download_failed
curl.exe -fLsS --retry 3 --retry-delay 2 "%BASE%/application-modernization-framework.zip.sha256" -o "%CHECKSUM%"
if errorlevel 1 goto :download_failed

echo [2/4] Verifying package integrity...
set "EXPECTED="
for /f "usebackq tokens=1" %%H in ("%CHECKSUM%") do set "EXPECTED=%%H"
if not defined EXPECTED (
  echo ERROR: Release checksum file is empty or invalid.
  goto :failed
)
if "!EXPECTED:~63,1!"=="" (
  echo ERROR: Release checksum must contain a 64-character SHA-256 hash.
  goto :failed
)
if not "!EXPECTED:~64,1!"=="" (
  echo ERROR: Release checksum must contain a 64-character SHA-256 hash.
  goto :failed
)
call :get_hash "%PACKAGE%"
if errorlevel 1 (
  echo ERROR: Could not calculate package SHA-256.
  goto :failed
)
set "ACTUAL=!HASH!"
if not defined ACTUAL (
  echo ERROR: Could not calculate package SHA-256.
  goto :failed
)
if /i not "!ACTUAL!"=="!EXPECTED!" (
  echo ERROR: SHA-256 verification failed. The package will not be installed.
  goto :failed
)

echo [3/4] Extracting package...
mkdir "%WORK%\package" >nul 2>&1
tar -xf "%PACKAGE%" -C "%WORK%\package"
if errorlevel 1 (
  echo ERROR: Could not extract the AMF package.
  goto :failed
)
if not exist "%WORK%\package\installer\install.cmd" (
  echo ERROR: Package structure is invalid: installer\install.cmd is missing.
  goto :failed
)
if not exist "%WORK%\package\VERSION" (
  echo ERROR: Package structure is invalid: VERSION is missing.
  goto :failed
)

echo [4/4] Installing AMF...
call "%WORK%\package\installer\install.cmd" "%WORK%\package"
set "RESULT=!ERRORLEVEL!"
rmdir /s /q "%WORK%" >nul 2>&1
exit /b !RESULT!

:download_failed
echo ERROR: Could not download the latest stable release assets.
echo The latest GitHub Release must contain the ZIP and its .sha256 file.
goto :failed

:failed
rmdir /s /q "%WORK%" >nul 2>&1
exit /b 1

:get_hash
set "HASH="
set "AMF_HASH_FILE=%~1"
for /f "usebackq delims=" %%H in (`powershell.exe -NoLogo -NoProfile -NonInteractive -Command "(Get-FileHash -LiteralPath $env:AMF_HASH_FILE -Algorithm SHA256).Hash" 2^>nul`) do set "HASH=%%H"
if not defined HASH exit /b 1
if "!HASH:~63,1!"=="" exit /b 1
if not "!HASH:~64,1!"=="" exit /b 1
exit /b 0
