@echo off
setlocal EnableExtensions
set "REPO=AndresHerencia/application-modernization-framework"
set "WORK=%TEMP%\amf-bootstrap-%RANDOM%-%RANDOM%"
mkdir "%WORK%" >nul 2>&1
if errorlevel 1 (
  echo ERROR: Cannot create temporary work directory.
  exit /b 1
)

where gh >nul 2>&1
if errorlevel 1 (
  echo ERROR: GitHub CLI is required. Install gh and authenticate with: gh auth login
  rmdir /s /q "%WORK%" >nul 2>&1
  exit /b 1
)
gh auth status >nul 2>&1
if errorlevel 1 (
  echo ERROR: GitHub CLI is not authenticated. Run: gh auth login
  rmdir /s /q "%WORK%" >nul 2>&1
  exit /b 1
)

echo Downloading the latest stable AMF release...
gh release download --repo "%REPO%" --pattern "application-modernization-framework-*.zip" --dir "%WORK%"
if errorlevel 1 (
  echo ERROR: Could not download the latest stable AMF package.
  rmdir /s /q "%WORK%" >nul 2>&1
  exit /b 1
)
set "PACKAGE="
for %%F in ("%WORK%\application-modernization-framework-*.zip") do set "PACKAGE=%%~fF"
if not defined PACKAGE (
  echo ERROR: AMF release ZIP was not found.
  rmdir /s /q "%WORK%" >nul 2>&1
  exit /b 1
)
mkdir "%WORK%\package" >nul 2>&1
tar -xf "%PACKAGE%" -C "%WORK%\package"
if errorlevel 1 (
  echo ERROR: Windows tar could not extract the package.
  rmdir /s /q "%WORK%" >nul 2>&1
  exit /b 1
)
call "%WORK%\package\installer\install.cmd" "%WORK%\package"
set "RESULT=%ERRORLEVEL%"
rmdir /s /q "%WORK%" >nul 2>&1
exit /b %RESULT%
