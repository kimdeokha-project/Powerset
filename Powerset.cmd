@echo off
setlocal
echo Powerset
"%SystemRoot%\System32\choice.exe" /c 12Q /n /m "[1] Install  [2] Update  [Q] Quit: "
set "POWERSET_MODE=%errorlevel%"
if not "%POWERSET_MODE%"=="1" if not "%POWERSET_MODE%"=="2" exit /b 0

"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) { throw 'WinGet is required. Install or repair Microsoft App Installer, then run Powerset again.' };" ^
    "$tempRoot = (Get-Item -LiteralPath ([IO.Path]::GetTempPath())).FullName;" ^
    "$work = Join-Path $tempRoot ('Powerset-' + [guid]::NewGuid().ToString('N'));" ^
    "New-Item -ItemType Directory -Path $work | Out-Null;" ^
    "try {" ^
    "    $archive = Join-Path $work 'Powerset.zip';" ^
    "    $files = Join-Path $work 'files';" ^
    "    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12;" ^
    "    Write-Host 'Downloading the latest Powerset package...';" ^
    "    Invoke-WebRequest 'https://github.com/kimdeokha-project/Powerset/releases/latest/download/Powerset.zip' -UseBasicParsing -OutFile $archive;" ^
    "    Add-Type -AssemblyName System.IO.Compression.FileSystem;" ^
    "    [IO.Compression.ZipFile]::ExtractToDirectory($archive, $files);" ^
    "    $installer = Join-Path $files 'scripts\start-powerset.ps1';" ^
    "    & $installer -Update:($env:POWERSET_MODE -eq '2');" ^
    "    $result = $LASTEXITCODE;" ^
    "} finally {" ^
    "    $resolved = (Resolve-Path -LiteralPath $work).ProviderPath;" ^
    "    if ((Split-Path -Parent $resolved) -eq $tempRoot) { Remove-Item -LiteralPath $resolved -Recurse -Force -ErrorAction SilentlyContinue }" ^
    "};" ^
    "exit $result"
set "powersetExit=%errorlevel%"
pause
exit /b %powersetExit%
