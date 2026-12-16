param([switch]$Update, [switch]$PrerequisitesAttempted)

$ErrorActionPreference = 'Stop'

$scripts = Join-Path $PSScriptRoot 'scripts'
if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Run this installer with PowerShell 7 (pwsh).' }
$env:Path = (@($env:Path -split ';') + @(
    [Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';'
    [Environment]::GetEnvironmentVariable('Path', 'User') -split ';'
) | Where-Object { $_ } | Select-Object -Unique) -join ';'
. (Join-Path $scripts 'install-winget-package.ps1')
$powersetFailures = [Collections.Generic.List[string]]::new()
if ($Update) { Write-Host 'Updating the Powerset configuration ...' -ForegroundColor Cyan }
if (-not $PrerequisitesAttempted) { Install-WingetPackage 'JanDeDobbeleer.OhMyPosh' }

foreach ($step in 'setup-powershell.ps1', 'setup-git-tree.ps1', 'setup-terminal-workspace.ps1',
    'setup-terminal-font.ps1', 'setup-neovim.ps1') {
    try {
        Write-Host "Running $step ..."
        & (Join-Path $scripts $step)
    } catch {
        $message = "${step}: $($_.Exception.Message)"
        $powersetFailures.Add($message)
        Write-Warning $message
    }
}

try {
    $modules = Join-Path (Split-Path -Parent $PROFILE.CurrentUserAllHosts) 'Modules'
    New-Item -ItemType Directory -Path $modules -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'modules\Powerset') -Destination $modules -Recurse -Force
    Get-ChildItem -LiteralPath (Join-Path $modules 'Powerset') -File | Unblock-File
} catch {
    $powersetFailures.Add("Powerset module: $($_.Exception.Message)")
}

if ($powersetFailures.Count) {
    Write-Warning 'Incomplete configuration steps:'
    $powersetFailures | ForEach-Object { Write-Warning "  $_" }
    Write-Host 'Run Powerset again to retry missing packages and configuration.'
    exit 1
}

Write-Host ''
Write-Host 'Powerset configuration applied.' -ForegroundColor Green
Write-Host 'Close all Windows Terminal windows and open a new one.'
Write-Host 'In PowerShell 7, run powerset --help or powerset keys.'
Write-Host 'Then run nvim once to install LazyVim plugins.'
