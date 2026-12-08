@echo off
setlocal
if /i "%~1"=="version" (
  if exist "%USERPROFILE%\.amf\version.txt" (
    type "%USERPROFILE%\.amf\version.txt"
    exit /b 0
  )
  echo AMF is not installed.
  exit /b 1
)
if /i "%~1"=="validate" (
  call "%USERPROFILE%\.amf\bin\validate.cmd"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="uninstall" (
  call "%USERPROFILE%\.amf\bin\uninstall.cmd"
  exit /b %ERRORLEVEL%
)
if /i "%~1"=="update" (
  call "%USERPROFILE%\.amf\bin\update.cmd"
  exit /b %ERRORLEVEL%
)
echo AMF commands: version, validate, update, uninstall
exit /b 0
