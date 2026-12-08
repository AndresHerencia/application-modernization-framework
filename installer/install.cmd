@echo off
setlocal EnableExtensions EnableDelayedExpansion
set "PACKAGE=%~1"
if not defined PACKAGE (
  echo Usage: install.cmd ^<extracted-package-directory^>
  exit /b 2
)
set "ROOT=%USERPROFILE%"
set "AMF=%ROOT%\.amf"
set "MANIFEST=%AMF%\manifest.txt"
set "VERSIONFILE=%PACKAGE%\VERSION"

if not exist "%VERSIONFILE%" (
  echo ERROR: Package VERSION file is missing.
  exit /b 1
)
if exist "%MANIFEST%" (
  echo ERROR: AMF is already installed. Use the update workflow; do not reinstall over it.
  exit /b 1
)

rem Preflight: never overwrite an existing file or skill directory.
for %%F in ("%PACKAGE%\.copilot\agents\*.agent.md") do if exist "%ROOT%\.copilot\agents\%%~nxF" (
  echo ERROR: Install conflict: %ROOT%\.copilot\agents\%%~nxF
  exit /b 1
)
for %%F in ("%PACKAGE%\.copilot\context\*.md") do if exist "%ROOT%\.copilot\context\%%~nxF" (
  echo ERROR: Install conflict: %ROOT%\.copilot\context\%%~nxF
  exit /b 1
)
for /d %%D in ("%PACKAGE%\.agents\skills\*") do if exist "%ROOT%\.agents\skills\%%~nxD" (
  echo ERROR: Install conflict: %ROOT%\.agents\skills\%%~nxD
  exit /b 1
)
if exist "%ROOT%\.copilot\copilot-instructions.md" (
  echo ERROR: Global copilot-instructions.md already exists.
  echo To preserve personal instructions, this installer will not modify or merge it.
  exit /b 1
)

echo Installing AMF assets...
mkdir "%ROOT%\.copilot\agents" 2>nul
mkdir "%ROOT%\.copilot\context" 2>nul
mkdir "%ROOT%\.agents\skills" 2>nul
mkdir "%ROOT%\.copilot" 2>nul
mkdir "%AMF%\bin" 2>nul

for %%F in ("%PACKAGE%\.copilot\agents\*.agent.md") do (
  copy /y "%%~fF" "%ROOT%\.copilot\agents\%%~nxF" >nul
  if errorlevel 1 goto :copy_failed
  call :register "%ROOT%\.copilot\agents\%%~nxF"
  if errorlevel 1 goto :copy_failed
)
for %%F in ("%PACKAGE%\.copilot\context\*.md") do (
  copy /y "%%~fF" "%ROOT%\.copilot\context\%%~nxF" >nul
  if errorlevel 1 goto :copy_failed
  call :register "%ROOT%\.copilot\context\%%~nxF"
  if errorlevel 1 goto :copy_failed
)
for /d %%D in ("%PACKAGE%\.agents\skills\*") do (
  robocopy "%%~fD" "%ROOT%\.agents\skills\%%~nxD" /E /COPY:DAT /R:1 /W:1 >nul
  if errorlevel 8 goto :copy_failed
  for /r "%ROOT%\.agents\skills\%%~nxD" %%F in (*) do (
    call :register "%%~fF"
    if errorlevel 1 goto :copy_failed
  )
)
copy /y "%PACKAGE%\.github\copilot-instructions.md" "%ROOT%\.copilot\copilot-instructions.md" >nul
if errorlevel 1 goto :copy_failed
call :register "%ROOT%\.copilot\copilot-instructions.md"
if errorlevel 1 goto :copy_failed

copy /y "%~f0" "%AMF%\bin\install.cmd" >nul
copy /y "%PACKAGE%\installer\validate.cmd" "%AMF%\bin\validate.cmd" >nul
copy /y "%PACKAGE%\installer\uninstall.cmd" "%AMF%\bin\uninstall.cmd" >nul
copy /y "%PACKAGE%\installer\cli\amf.cmd" "%AMF%\bin\amf.cmd" >nul
if errorlevel 1 goto :copy_failed
copy /y "%VERSIONFILE%" "%AMF%\version.txt" >nul

> "%AMF%\installed.flag" echo AMF installed
call :add_user_path "%AMF%\bin"
echo.
echo AMF %VERSION% installed successfully.
echo Command: amf version
echo Open a new terminal if the amf command is not yet available.
exit /b 0

:register
set "TARGET=%~1"
set "HASH="
for /f "tokens=*" %%H in ('certutil -hashfile "%TARGET%" SHA256 ^| findstr /r /i "^[0-9a-f][0-9a-f ]*$"') do set "HASH=%%H"
set "HASH=!HASH: =!"
if not defined HASH (
  echo ERROR: Could not calculate SHA-256 for "%TARGET%".
  exit /b 1
)
>> "%MANIFEST%" echo %TARGET%^|!HASH!
exit /b 0

:add_user_path
set "BIN=%~1"
set "USERPATH="
for /f "tokens=1,2,*" %%A in ('reg query "HKCU\Environment" /v Path 2^>nul ^| findstr /i "REG_"') do set "USERPATH=%%C"
echo(!USERPATH!| findstr /i /c:"%BIN%" >nul
if errorlevel 1 (
  if defined USERPATH (set "NEWPATH=!USERPATH!;%BIN%") else set "NEWPATH=%BIN%"
  reg add "HKCU\Environment" /v Path /t REG_EXPAND_SZ /d "!NEWPATH!" /f >nul
  if errorlevel 1 echo WARNING: Add "%BIN%" to your user PATH manually.
)
exit /b 0

:copy_failed
echo ERROR: Installation stopped. Some files may have been copied.
echo Do not rerun install over these files. Remove only files created by this incomplete attempt.
exit /b 1
