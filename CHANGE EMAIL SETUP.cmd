@echo off
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-windows.ps1" -ResetEmail
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" pause
