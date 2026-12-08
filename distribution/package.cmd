@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "ROOT=%~dp0.."
set "ARTIFACTS=%~dp0artifacts"
set "STAGE=%TEMP%\amf-package-%RANDOM%-%RANDOM%"
set "VERSION="
for /f "usebackq delims=" %%V in ("%ROOT%\VERSION") do set "VERSION=%%V"
if not defined VERSION (
  echo ERROR: VERSION is empty or missing.
  exit /b 1
)
for %%T in (tar.exe robocopy.exe powershell.exe) do (
  where %%T >nul 2>&1
  if errorlevel 1 (
    echo ERROR: Required Windows utility %%T was not found.
    exit /b 1
  )
)
mkdir "%STAGE%" >nul 2>&1
if errorlevel 1 (
  echo ERROR: Cannot create staging directory.
  exit /b 1
)
mkdir "%ARTIFACTS%" >nul 2>&1
for %%D in (.agents .copilot .github installer) do (
  if not exist "%ROOT%\%%D" (
    echo ERROR: Required folder %%D is missing.
    goto :failed
  )
  robocopy "%ROOT%\%%D" "%STAGE%\%%D" /E /COPY:DAT /R:1 /W:1 >nul
  if errorlevel 8 (
    echo ERROR: Failed to stage %%D.
    goto :failed
  )
)
copy /y "%ROOT%\VERSION" "%STAGE%\VERSION" >nul
if errorlevel 1 goto :failed
set "VERSIONED=%ARTIFACTS%\application-modernization-framework-v%VERSION%.zip"
set "STABLE=%ARTIFACTS%\application-modernization-framework.zip"
set "CHECKSUM=%ARTIFACTS%\application-modernization-framework.zip.sha256"
if exist "%VERSIONED%" del /f /q "%VERSIONED%"
tar.exe -a -c -f "%VERSIONED%" -C "%STAGE%" .
if errorlevel 1 (
  echo ERROR: Versioned package creation failed.
  goto :failed
)
copy /y "%VERSIONED%" "%STABLE%" >nul
if errorlevel 1 goto :failed
set "AMF_PACKAGE_FILE=%STABLE%"
set "AMF_CHECKSUM_FILE=%CHECKSUM%"
powershell.exe -NoLogo -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; (Get-FileHash -LiteralPath $env:AMF_PACKAGE_FILE -Algorithm SHA256).Hash | Set-Content -LiteralPath $env:AMF_CHECKSUM_FILE -Encoding ASCII"
if errorlevel 1 (
  echo ERROR: Could not create SHA-256 checksum file.
  goto :failed
)
rmdir /s /q "%STAGE%" >nul 2>&1
echo.
echo AMF %VERSION% release assets created:
echo   %VERSIONED%
echo   %STABLE%
echo   %CHECKSUM%
echo Upload the stable ZIP and its .sha256 file to the GitHub Release.
exit /b 0

:failed
rmdir /s /q "%STAGE%" >nul 2>&1
exit /b 1
