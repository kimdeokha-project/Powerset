param([switch]$Update)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'install-winget-package.ps1')

$installer = Join-Path (Split-Path -Parent $PSScriptRoot) 'install.ps1'
if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) {
    throw 'Extract the full powerset ZIP before running the launcher.'
}

if (-not (Get-Command pwsh.exe -ErrorAction SilentlyContinue)) {
    Install-WingetPackage 'Microsoft.PowerShell'
}
if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) {
    Install-WingetPackage 'Git.Git'
}
if (-not (Get-AppxPackage -Name 'Microsoft.WindowsTerminal*') -and
    -not (Get-Command wt.exe -ErrorAction SilentlyContinue)) {
    Install-WingetPackage 'Microsoft.WindowsTerminal'
}

# Pick up PATH changes from WinGet before starting PowerShell 7.
$env:Path = @($env:Path; [Environment]::GetEnvironmentVariable('Path', 'Machine');
    [Environment]::GetEnvironmentVariable('Path', 'User')) -join ';'
$pwsh = Get-Command pwsh.exe -ErrorAction Stop
[string[]]$installerArgs = if ($Update) { '-Update' }
& $pwsh.Source -NoLogo -NoProfile -ExecutionPolicy Bypass -File $installer @installerArgs
exit $LASTEXITCODE
