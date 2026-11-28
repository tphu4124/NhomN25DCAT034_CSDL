@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_demo.ps1"
set "demoExit=%ERRORLEVEL%"
pause
exit /b %demoExit%
