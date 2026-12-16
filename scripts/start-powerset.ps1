param([switch]$Update)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'install-winget-package.ps1')

$installer = Join-Path (Split-Path -Parent $PSScriptRoot) 'install.ps1'
if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) {
    throw 'Extract the full powerset ZIP before running the launcher.'
}

$powersetFailures = [Collections.Generic.List[string]]::new()
if (Get-Command winget.exe -ErrorAction SilentlyContinue) {
    Write-Host 'Updating the WinGet source ...' -ForegroundColor Cyan
    & winget.exe source update --name winget --disable-interactivity
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "WinGet source update failed (exit $LASTEXITCODE). Trying packages with the existing source."
    }
}

Install-WingetPackage 'Microsoft.PowerShell'
Install-WingetPackage 'Microsoft.WindowsTerminal'
Install-WingetPackage 'JanDeDobbeleer.OhMyPosh'
Install-WingetPackage 'Git.Git'

# Pick up PATH changes from WinGet before starting PowerShell 7.
$env:Path = @($env:Path; [Environment]::GetEnvironmentVariable('Path', 'Machine');
    [Environment]::GetEnvironmentVariable('Path', 'User')) -join ';'
$pwsh = Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe'
if (-not (Test-Path -LiteralPath $pwsh -PathType Leaf)) {
    $command = Get-Command pwsh.exe -ErrorAction SilentlyContinue
    $pwsh = $command.Source
}
$installerExit = 1
if ($pwsh) {
    $installerArgs = @('-PrerequisitesAttempted')
    if ($Update) { $installerArgs += '-Update' }
    & $pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -File $installer @installerArgs
    $installerExit = $LASTEXITCODE
} else {
    $powersetFailures.Add('PowerShell 7 is unavailable. Profile and workspace configuration could not run.')
}

if ($powersetFailures.Count) {
    Write-Warning 'Incomplete prerequisite steps:'
    $powersetFailures | ForEach-Object { Write-Warning "  $_" }
    Write-Host 'Run Powerset again to retry missing packages.'
    exit 1
}
exit $installerExit
