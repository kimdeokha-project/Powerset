param([Parameter(Mandatory)][string]$RepairLog)

$ErrorActionPreference = 'Stop'

function Test-WinGet {
    $winget = Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $winget) { return $false }
    & $winget.Source --version 2>$null | Out-Null
    return $LASTEXITCODE -eq 0
}

function Register-AppInstaller {
    try {
        Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe
    } catch {
        Write-Warning "App Installer registration failed: $($_.Exception.Message)"
    }
}

if (Test-WinGet) { return }
Register-AppInstaller
if (Test-WinGet) { return }

$repair = @'
$ErrorActionPreference = 'Stop'
Start-Transcript -LiteralPath '__REPAIR_LOG__' | Out-Null
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    Install-PackageProvider -Name NuGet -Force | Out-Null
    Install-Module -Name Microsoft.WinGet.Client -Force -Repository PSGallery -Scope CurrentUser
    Repair-WinGetPackageManager -AllUsers
} catch {
    Write-Error $_ -ErrorAction Continue
    exit 1
} finally {
    Stop-Transcript | Out-Null
}
'@
$repair = $repair.Replace('__REPAIR_LOG__', $RepairLog.Replace("'", "''"))
$command = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($repair))
Write-Host 'Windows may ask for administrator approval to install or repair WinGet.'
$process = Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -Verb RunAs -WindowStyle Hidden -Wait -PassThru `
    -ArgumentList '-NoLogo', '-NoProfile', '-EncodedCommand', $command
if ($process.ExitCode -ne 0) {
    throw "WinGet repair failed (exit $($process.ExitCode)). See '$RepairLog'."
}
if (-not (Test-WinGet)) { Register-AppInstaller }
if (-not (Test-WinGet)) { throw "WinGet still cannot run for this user. See '$RepairLog'." }
