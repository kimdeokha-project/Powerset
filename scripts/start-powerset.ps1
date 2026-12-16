param([switch]$Update)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'install-winget-package.ps1')

$installer = Join-Path (Split-Path -Parent $PSScriptRoot) 'install.ps1'
if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) {
    throw 'Extract the full powerset ZIP before running the launcher.'
}

if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'WinGet is required. Install or repair Microsoft App Installer, then run Powerset again.'
}
Write-Host 'Updating the WinGet source ...' -ForegroundColor Cyan
& winget.exe source update --name winget --disable-interactivity
if ($LASTEXITCODE -ne 0) { throw "WinGet source update failed (exit $LASTEXITCODE)." }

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
    if (-not $command) { throw 'PowerShell 7 was installed but pwsh.exe could not be found.' }
    $pwsh = $command.Source
}
[string[]]$installerArgs = if ($Update) { '-Update' }
& $pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -File $installer @installerArgs
exit $LASTEXITCODE
