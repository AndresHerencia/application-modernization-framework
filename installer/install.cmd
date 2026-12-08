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
set "CURRENT_SKILL="
set "LAST_TARGET="

for %%T in (powershell.exe robocopy.exe reg.exe) do (
  where %%T >nul 2>&1
  if errorlevel 1 (
    echo ERROR: Required Windows utility %%T was not found.
    exit /b 1
  )
)
if not exist "%VERSIONFILE%" (
  echo ERROR: Package VERSION file is missing.
  exit /b 1
)
for /f "usebackq delims=" %%V in ("%VERSIONFILE%") do set "VERSION=%%V"
if not defined VERSION (
  echo ERROR: Package VERSION is empty.
  exit /b 1
)

rem Never reuse an existing AMF control directory: it may belong to an older installation.
if exist "%AMF%" (
  echo ERROR: An existing AMF management directory was found at "%AMF%".
  echo Back up the directory and remove the previous installation using its matching uninstall procedure.
  echo This installer will not overwrite existing management files or manifests.
  exit /b 1
)

rem Validate package layout before changing the user profile.
for %%D in ("%PACKAGE%\.agents\skills" "%PACKAGE%\.copilot\agents" "%PACKAGE%\.copilot\context" "%PACKAGE%\.github" "%PACKAGE%\installer\cli") do if not exist "%%~D" (
  echo ERROR: Required package folder is missing: %%~D
  exit /b 1
)
for %%F in ("%PACKAGE%\installer\validate.cmd" "%PACKAGE%\installer\uninstall.cmd" "%PACKAGE%\installer\update.cmd" "%PACKAGE%\installer\cli\amf.cmd" "%PACKAGE%\.github\copilot-instructions.md") do if not exist "%%~F" (
  echo ERROR: Required package file is missing: %%~F
  exit /b 1
)

rem Preflight: do not overwrite user-managed files or skill folders.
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
  echo To preserve personal instructions, this installer will not overwrite or merge it.
  exit /b 1
)

rem Create target folders only after all conflicts have been checked.
mkdir "%ROOT%\.copilot\agents" 2>nul
mkdir "%ROOT%\.copilot\context" 2>nul
mkdir "%ROOT%\.agents\skills" 2>nul
mkdir "%ROOT%\.copilot" 2>nul
mkdir "%AMF%\bin" 2>nul
if not exist "%AMF%\bin" (
  echo ERROR: Cannot create AMF management directory.
  goto :rollback
)

> "%MANIFEST%" echo AMF-MANIFEST-V1
if errorlevel 1 (
  echo ERROR: Cannot create installation manifest.
  goto :rollback
)

echo Installing AMF %VERSION% assets...
for %%F in ("%PACKAGE%\.copilot\agents\*.agent.md") do (
  set "LAST_TARGET=%ROOT%\.copilot\agents\%%~nxF"
  copy /y "%%~fF" "!LAST_TARGET!" >nul
  if errorlevel 1 goto :copy_failed
  call :register "!LAST_TARGET!"
  if errorlevel 1 goto :copy_failed
  set "LAST_TARGET="
)
for %%F in ("%PACKAGE%\.copilot\context\*.md") do (
  set "LAST_TARGET=%ROOT%\.copilot\context\%%~nxF"
  copy /y "%%~fF" "!LAST_TARGET!" >nul
  if errorlevel 1 goto :copy_failed
  call :register "!LAST_TARGET!"
  if errorlevel 1 goto :copy_failed
  set "LAST_TARGET="
)
rem Copy and register each skill immediately so rollback can clean up even if a later skill fails.
rem Each distributable skill is self-contained in SKILL.md.
for /d %%D in ("%PACKAGE%\.agents\skills\*") do (
  set "CURRENT_SKILL=%ROOT%\.agents\skills\%%~nxD"
  robocopy "%%~fD" "!CURRENT_SKILL!" /E /COPY:DAT /R:1 /W:1 >nul
  if errorlevel 8 goto :skill_failed
  if not exist "!CURRENT_SKILL!\SKILL.md" (
    echo ERROR: Skill entry point is missing: !CURRENT_SKILL!\SKILL.md
    goto :skill_failed
  )
  call :register "!CURRENT_SKILL!\SKILL.md"
  if errorlevel 1 goto :skill_failed
  set "CURRENT_SKILL="
)
set "LAST_TARGET=%ROOT%\.copilot\copilot-instructions.md"
copy /y "%PACKAGE%\.github\copilot-instructions.md" "!LAST_TARGET!" >nul
if errorlevel 1 goto :copy_failed
call :register "!LAST_TARGET!"
if errorlevel 1 goto :copy_failed
set "LAST_TARGET="

rem Install management commands only after all framework assets are registered.
copy /y "%~f0" "%AMF%\bin\install.cmd" >nul
if errorlevel 1 goto :management_failed
copy /y "%PACKAGE%\installer\validate.cmd" "%AMF%\bin\validate.cmd" >nul
if errorlevel 1 goto :management_failed
copy /y "%PACKAGE%\installer\uninstall.cmd" "%AMF%\bin\uninstall.cmd" >nul
if errorlevel 1 goto :management_failed
copy /y "%PACKAGE%\installer\update.cmd" "%AMF%\bin\update.cmd" >nul
if errorlevel 1 goto :management_failed
copy /y "%PACKAGE%\installer\cli\amf.cmd" "%AMF%\bin\amf.cmd" >nul
if errorlevel 1 goto :management_failed
copy /y "%VERSIONFILE%" "%AMF%\version.txt" >nul
if errorlevel 1 goto :management_failed
> "%AMF%\installed.flag" echo AMF installed
if errorlevel 1 goto :management_failed

if /i "%AMF_SKIP_PATH%"=="1" (
  echo Test mode: user PATH was not modified.
) else (
  call :add_user_path "%AMF%\bin"
)
echo.
echo AMF %VERSION% installed successfully.
echo Run: amf version
echo Run: amf validate
echo Open a new CMD window if the amf command is not yet available.
exit /b 0

:register
set "TARGET=%~1"
call :get_hash "%TARGET%"
if errorlevel 1 (
  echo ERROR: Could not calculate SHA-256 for "%TARGET%".
  exit /b 1
)
>> "%MANIFEST%" echo(!TARGET!^|!HASH!
if errorlevel 1 exit /b 1
exit /b 0

:get_hash
set "HASH="
set "AMF_HASH_FILE=%~1"
for /f "usebackq delims=" %%H in (`powershell.exe -NoLogo -NoProfile -NonInteractive -Command "(Get-FileHash -LiteralPath $env:AMF_HASH_FILE -Algorithm SHA256).Hash" 2^>nul`) do set "HASH=%%H"
if not defined HASH exit /b 1
if "!HASH:~63,1!"=="" exit /b 1
if not "!HASH:~64,1!"=="" exit /b 1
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

:skill_failed
if defined CURRENT_SKILL if exist "!CURRENT_SKILL!" rmdir /s /q "!CURRENT_SKILL!" >nul 2>&1
goto :copy_failed

:management_failed
echo ERROR: Could not install AMF management commands.
goto :rollback

:copy_failed
echo ERROR: Installation failed while copying or registering assets.
:rollback
echo Rolling back files created by this installation attempt...
if exist "%MANIFEST%" for /f "usebackq tokens=1,* delims=|" %%A in ("%MANIFEST%") do (
  if /i not "%%A"=="AMF-MANIFEST-V1" (
    set "TARGET=%%A"
    set "EXPECTED=%%B"
    if exist "!TARGET!" (
      call :get_hash "!TARGET!"
      if not errorlevel 1 if /i "!HASH!"=="!EXPECTED!" del /f /q "!TARGET!" >nul
    )
  )
)
rem The AMF directory did not exist before this installation (preflight above).
del /f /q "%AMF%\bin\install.cmd" "%AMF%\bin\validate.cmd" "%AMF%\bin\uninstall.cmd" "%AMF%\bin\update.cmd" "%AMF%\bin\amf.cmd" 2>nul
del /f /q "%MANIFEST%" "%AMF%\version.txt" "%AMF%\installed.flag" 2>nul
rmdir "%AMF%\bin" 2>nul
rmdir "%AMF%" 2>nul
echo Rollback completed for files created by this installation attempt.
exit /b 1
