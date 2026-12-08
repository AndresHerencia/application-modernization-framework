@echo off
setlocal EnableExtensions
set "REPOSITORY=AndresHerencia/application-modernization-framework"
set "WORK=%TEMP%\amf-bootstrap-%RANDOM%-%RANDOM%"
mkdir "%WORK%" || exit /b 1

where gh >nul 2>nul
if errorlevel 1 (
  echo ERROR: GitHub CLI is required. Install gh and run gh auth login.
  exit /b 1
)
gh auth status >nul 2>nul
if errorlevel 1 (
  echo ERROR: GitHub CLI is not authenticated. Run gh auth login and retry.
  exit /b 1
)

echo Downloading latest stable AMF release...
gh release download --repo "%REPOSITORY%" --pattern "application-modernization-framework-*.zip" --dir "%WORK%"
if errorlevel 1 (
  echo ERROR: Could not download the latest release asset.
  rmdir /s /q "%WORK%" 2>nul
  exit /b 1
)

for %%F in ("%WORK%\application-modernization-framework-*.zip") do set "PACKAGE=%%~fF"
if not exist "%PACKAGE%" (
  echo ERROR: AMF package ZIP not found.
  rmdir /s /q "%WORK%" 2>nul
  exit /b 1
)

mkdir "%WORK%\expanded"
tar -xf "%PACKAGE%" -C "%WORK%\expanded"
if errorlevel 1 (
  echo ERROR: Could not extract AMF package.
  rmdir /s /q "%WORK%" 2>nul
  exit /b 1
)

echo Installing AMF...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%WORK%\expanded\installer\install.ps1" -PackagePath "%PACKAGE%"
set "RESULT=%ERRORLEVEL%"
rmdir /s /q "%WORK%" 2>nul
if not "%RESULT%"=="0" exit /b %RESULT%
echo.
echo AMF installation completed. Open a new terminal and run: amf version
exit /b 0
