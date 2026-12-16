@echo off
setlocal EnableExtensions DisableDelayedExpansion
echo Powerset
"%SystemRoot%\System32\choice.exe" /c 12Q /n /m "[1] Install  [2] Update  [Q] Quit: "
set "mode=%errorlevel%"
if "%mode%"=="3" exit /b 0
if not "%mode%"=="1" if not "%mode%"=="2" exit /b 1

set "work=%LOCALAPPDATA%\Powerset\Setup\%RANDOM%-%RANDOM%"
mkdir "%work%"
if errorlevel 1 goto :work_failed
set "log=%work%\setup.log"
set "failed=0"
> "%log%" echo Powerset setup, mode %mode%

"%SystemRoot%\System32\where.exe" /q winget.exe
if errorlevel 1 goto :no_winget
echo Updating WinGet source. Details: "%log%"
winget.exe source update --name winget --disable-interactivity >> "%log%" 2>&1
if errorlevel 1 echo Source update failed. Trying packages with the existing source.
call :package Microsoft.PowerShell
call :package Microsoft.WindowsTerminal
call :package JanDeDobbeleer.OhMyPosh
call :package Git.Git
goto :find_powershell

:no_winget
echo WinGet is unavailable. Install or repair Microsoft App Installer.
>> "%log%" echo WinGet is unavailable.
set "failed=1"

:find_powershell
set "pwsh=%ProgramFiles%\PowerShell\7\pwsh.exe"
if exist "%pwsh%" goto :verify_powershell
set "pwsh=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe"
if exist "%pwsh%" goto :verify_powershell
set "pwsh=pwsh.exe"

:verify_powershell
"%pwsh%" -NoLogo -NoProfile -Command "if ($PSVersionTable.PSVersion.Major -lt 7) { exit 1 }" >> "%log%" 2>&1
if errorlevel 1 (
    echo PowerShell 7 could not start. See "%log%".
    set "failed=1"
    goto :finish
)

set "installer=%~dp0install.ps1"
if exist "%installer%" goto :configure
echo Downloading the latest Powerset settings...
"%SystemRoot%\System32\curl.exe" --fail --location --retry 2 --output "%work%\Powerset.zip" "https://github.com/kimdeokha-project/Powerset/releases/latest/download/Powerset.zip" >> "%log%" 2>&1
if errorlevel 1 goto :payload_failed
"%SystemRoot%\System32\tar.exe" -xf "%work%\Powerset.zip" -C "%work%" >> "%log%" 2>&1
if errorlevel 1 goto :payload_failed
set "installer=%work%\install.ps1"
if not exist "%installer%" goto :payload_failed

:configure
set "update="
if "%mode%"=="2" set "update=-Update"
echo Applying Powerset settings. Details: "%log%"
"%pwsh%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%installer%" -PrerequisitesAttempted %update% >> "%log%" 2>&1
if errorlevel 1 set "failed=1"
goto :finish

:payload_failed
echo Could not download or extract Powerset.zip.
set "failed=1"

:finish
rem PowerShell and WinGet write UTF-8 to the redirected log.
for /f "tokens=2 delims=:" %%A in ('chcp') do for /f %%B in ("%%A") do set "originalCodePage=%%B"
chcp 65001 > nul
type "%log%"
if defined originalCodePage chcp %originalCodePage% > nul
if "%failed%"=="0" echo Powerset finished. Reopen Windows Terminal and run nvim once.
if "%failed%"=="1" echo Powerset finished with incomplete steps. See "%log%".
pause
exit /b %failed%

:work_failed
echo Could not create the setup directory "%work%".
pause
exit /b 1

:package
echo Checking %~1...
call :installed "%~1"
if not errorlevel 1 exit /b 0
echo Installing %~1...
winget.exe install --id "%~1" --exact --source winget --accept-package-agreements --accept-source-agreements --silent --disable-interactivity --no-upgrade >> "%log%" 2>&1
if not errorlevel 1 exit /b 0
call :installed "%~1"
if not errorlevel 1 exit /b 0
echo Retrying %~1...
winget.exe install --id "%~1" --exact --source winget --accept-package-agreements --accept-source-agreements --silent --disable-interactivity --no-upgrade >> "%log%" 2>&1
if not errorlevel 1 exit /b 0
call :installed "%~1"
if not errorlevel 1 exit /b 0
echo Could not install %~1. Continuing with other packages.
>> "%log%" echo Could not install %~1.
set "failed=1"
exit /b 1

:installed
winget.exe list --id "%~1" --exact --source winget --accept-source-agreements --disable-interactivity > "%work%\package.txt" 2>&1
if errorlevel 1 exit /b 1
"%SystemRoot%\System32\findstr.exe" /i /l /c:"%~1" "%work%\package.txt" > nul
exit /b %errorlevel%
