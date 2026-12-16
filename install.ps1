param([switch]$Update)

$ErrorActionPreference = 'Stop'

$scripts = Join-Path $PSScriptRoot 'scripts'
if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'Run this installer with PowerShell 7 (pwsh).' }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git is required. Run Install-Powerset.cmd or Update-Powerset.cmd first.' }

# Applies to the shared WinGet helper in this script and the component installers.
if ($Update) { $PSDefaultParameterValues = @{ 'Install-WingetPackage:SkipInstalled' = $true } }

. (Join-Path $scripts 'install-winget-package.ps1')
Install-WingetPackage 'JanDeDobbeleer.OhMyPosh'
& (Join-Path $scripts 'setup-powershell.ps1')
& (Join-Path $scripts 'setup-git-tree.ps1')
& (Join-Path $scripts 'setup-terminal-workspace.ps1')
& (Join-Path $scripts 'setup-terminal-font.ps1')
& (Join-Path $scripts 'setup-neovim.ps1')

$modules = Join-Path (Split-Path -Parent $PROFILE.CurrentUserAllHosts) 'Modules'
New-Item -ItemType Directory -Path $modules -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'modules\Powerset') -Destination $modules -Recurse -Force
Get-ChildItem -LiteralPath (Join-Path $modules 'Powerset') -File | Unblock-File

Write-Host ''
Write-Host 'powerset setup is complete.' -ForegroundColor Green
Write-Host 'Close all Windows Terminal windows and open a new one.'
Write-Host 'In PowerShell 7, run powerset --help or powerset keys.'
Write-Host 'Then run nvim once to install LazyVim plugins.'
