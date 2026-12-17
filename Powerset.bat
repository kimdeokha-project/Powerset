@echo off
setlocal EnableExtensions DisableDelayedExpansion
if "%~1"=="--installer-install" goto :setup
if "%~1"=="--installer-update" goto :setup
if defined POWERSET_SETUP_SHELL goto :setup
set "POWERSET_SETUP_SHELL=1"
set "reinstallArg="
if /i "%~1"=="--reinstall-packages" set "reinstallArg=--reinstall-packages"
rem Keep the console available even if setup exits before reaching :finish.
"%ComSpec%" /d /s /k ""%~f0" %reinstallArg%"
exit /b %errorlevel%

:setup
set "POWERSET_SETUP_SHELL="
set "POWERSET_REINSTALL_PACKAGES="
if /i "%~1"=="--reinstall-packages" set "POWERSET_REINSTALL_PACKAGES=1"
echo Powerset
if "%~1"=="--installer-install" (
    set "mode=1"
    goto :start
)
if "%~1"=="--installer-update" (
    set "mode=2"
    goto :start
)
"%SystemRoot%\System32\choice.exe" /c 12Q /n /m "[1] Install  [2] Update  [Q] Quit: "
set "mode=%errorlevel%"
if "%mode%"=="3" exit /b 0
if not "%mode%"=="1" if not "%mode%"=="2" exit /b 1

:start
set "work=%LOCALAPPDATA%\Powerset\Setup\%RANDOM%-%RANDOM%"
mkdir "%work%"
if errorlevel 1 goto :work_failed
set "log=%work%\setup.log"
set "failed=0"
rem Use UTF-8 before WinGet writes localized text to the log.
for /f "tokens=2 delims=:" %%A in ('chcp') do for /f %%B in ("%%A") do set "originalCodePage=%%B"
chcp 65001 > nul
> "%log%" echo Powerset setup, mode %mode%

winget.exe --version >> "%log%" 2>&1
if "%errorlevel%"=="0" goto :winget_ready
if not exist "%~dp0scripts\ensure-winget.ps1" goto :no_winget
echo Preparing WinGet. Windows may ask for administrator approval...
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\ensure-winget.ps1" -RepairLog "%work%\winget-repair.log" >> "%log%" 2>&1
if not "%errorlevel%"=="0" goto :no_winget
echo WinGet is ready.

:winget_ready
echo Updating WinGet source. Details: "%log%"
winget.exe source update --name winget --disable-interactivity >> "%log%" 2>&1
if errorlevel 1 (
    echo Source update failed. Trying packages with the existing source.
) else (
    echo WinGet source update complete.
)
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
echo Checking PowerShell 7...
"%pwsh%" -NoLogo -NoProfile -Command "if ($PSVersionTable.PSVersion.Major -lt 7) { exit 1 }" >> "%log%" 2>&1
if errorlevel 1 (
    echo PowerShell 7 could not start. See "%log%".
    set "failed=1"
    goto :finish
)

set "installer=%~dp0install.ps1"
if exist "%installer%" goto :configure
echo Downloading the Powerset download script from GitHub...
"%pwsh%" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$PSStyle.OutputRendering = 'PlainText'; $download = Join-Path $env:work 'download-powerset.ps1'; try { Invoke-WebRequest 'https://raw.githubusercontent.com/kimdeokha-project/Powerset/main/scripts/download-powerset.ps1' -OutFile $download -MaximumRetryCount 2 -ErrorAction Stop } catch { ('GitHub download failed: ' + $_.Exception.Message) | Tee-Object -FilePath $env:log -Append; exit 1 }; & $env:pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -File $download 2>&1 | Tee-Object -FilePath $env:log -Append; exit $LASTEXITCODE"
if errorlevel 1 goto :payload_failed
set "installer=%work%\install.ps1"
if not exist "%installer%" goto :payload_failed

:configure
set "update="
if "%mode%"=="2" set "update=-Update"
set "powersetVersion="
if exist "%~dp0release.ini" for /f "usebackq tokens=1,2 delims==" %%A in ("%~dp0release.ini") do if /i "%%A"=="Version" set "powersetVersion=%%B"
echo Applying Powerset settings. Details: "%log%"
"%pwsh%" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$PSStyle.OutputRendering = 'PlainText'; & $env:pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -File $env:installer -PrerequisitesAttempted %update% 2>&1 | Tee-Object -FilePath $env:log -Append; $result = $LASTEXITCODE; if ($result -eq 0 -and $env:failed -eq '0' -and $env:powersetVersion) { try { [IO.File]::WriteAllText((Join-Path $env:LOCALAPPDATA 'Powerset\installed-version.txt'), $env:powersetVersion) } catch { ('Could not save the installed version: ' + $_.Exception.Message) | Tee-Object -FilePath $env:log -Append; exit 1 } }; exit $result"
if errorlevel 1 set "failed=1"
goto :finish

:payload_failed
echo Could not download Powerset settings from GitHub. See "%log%".
set "failed=1"

:finish
if defined originalCodePage chcp %originalCodePage% > nul
if "%failed%"=="0" echo Powerset finished. Reopen Windows Terminal and run nvim once.
if "%failed%"=="1" echo Powerset finished with incomplete steps.
echo Full setup log: "%log%"
exit /b %failed%

:work_failed
echo Could not create the setup directory "%work%".
exit /b 1

:package
set "installOption=--force"
if defined POWERSET_REINSTALL_PACKAGES goto :install_package_start
set "installOption=--no-upgrade"
echo Checking %~1...
call :installed "%~1"
if not errorlevel 1 (
    echo Already installed: %~1
    exit /b 0
)
:install_package_start
set "busyRetries=8"
set "retried=0"
:install_package
echo Installing %~1. Waiting for WinGet to finish...
winget.exe install --id "%~1" --exact --source winget --accept-package-agreements --accept-source-agreements --silent --disable-interactivity %installOption% >> "%log%" 2>&1
set "installExit=%errorlevel%"
if "%installExit%"=="0" goto :package_installed
if defined POWERSET_REINSTALL_PACKAGES goto :check_install_error
call :installed "%~1"
if not errorlevel 1 goto :package_installed
:check_install_error
rem WinGet maps MSI 1618 to 0x8A150102 (signed decimal below).
if "%installExit%"=="1618" goto :installer_busy
if "%installExit%"=="-1978334974" goto :installer_busy
if "%retried%"=="1" goto :package_failed
set "retried=1"
echo Retrying %~1...
goto :install_package

:installer_busy
if "%busyRetries%"=="0" goto :package_failed
echo Another Windows installation is running. Retrying %~1 in 15 seconds...
>> "%log%" echo Another Windows installation is running. Retrying %~1 in 15 seconds...
set /a busyRetries-=1
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "Start-Sleep -Seconds 15"
goto :install_package

:package_installed
echo Installed: %~1
exit /b 0

:package_failed
echo Could not install %~1. Continuing with other packages.
>> "%log%" echo Could not install %~1.
set "failed=1"
exit /b 1

:installed
winget.exe list --id "%~1" --exact --source winget --accept-source-agreements --disable-interactivity > "%work%\package.txt" 2>&1
if errorlevel 1 exit /b 1
"%SystemRoot%\System32\findstr.exe" /i /l /c:"%~1" "%work%\package.txt" > nul
exit /b %errorlevel%
