@echo off
setlocal EnableExtensions
set "ROOT=%~dp0.."
for /f "usebackq delims=" %%V in ("%ROOT%\VERSION") do set "VERSION=%%V"
if not defined VERSION (
  echo ERROR: VERSION is empty or missing.
  exit /b 1
)
set "STAGE=%TEMP%\amf-package-%RANDOM%-%RANDOM%"
set "OUT=%~dp0artifacts"
mkdir "%STAGE%" >nul 2>&1
mkdir "%OUT%" >nul 2>&1
for %%D in (.agents .copilot .github installer) do (
  if not exist "%ROOT%\%%D" (
    echo ERROR: Required folder %%D is missing.
    rmdir /s /q "%STAGE%" >nul 2>&1
    exit /b 1
  )
  robocopy "%ROOT%\%%D" "%STAGE%\%%D" /E /COPY:DAT /R:1 /W:1 >nul
  if errorlevel 8 (
    echo ERROR: Failed to stage %%D.
    rmdir /s /q "%STAGE%" >nul 2>&1
    exit /b 1
  )
)
copy /y "%ROOT%\VERSION" "%STAGE%\VERSION" >nul
tar -a -c -f "%OUT%\application-modernization-framework-v%VERSION%.zip" -C "%STAGE%" .
set "RESULT=%ERRORLEVEL%"
rmdir /s /q "%STAGE%" >nul 2>&1
if not "%RESULT%"=="0" (
  echo ERROR: Package creation failed.
  exit /b %RESULT%
)
echo Package created: %OUT%\application-modernization-framework-v%VERSION%.zip
