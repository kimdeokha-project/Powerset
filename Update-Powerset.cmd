@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-powerset.ps1" -Update
set "powersetExit=%errorlevel%"
pause
exit /b %powersetExit%
