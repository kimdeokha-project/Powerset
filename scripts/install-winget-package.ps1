$ErrorActionPreference = 'Stop'
function Install-WingetPackage {
    param([Parameter(Mandatory)][string]$Id)
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'winget not found. Install or repair App Installer first.'
    }
    $found = & winget list --id $Id --exact --source winget --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -eq 0 -and (($found | Out-String) -match [regex]::Escape($Id))) {
        Write-Host "Already installed: $Id"
        return
    }
    Write-Host "Ensuring $Id is installed (winget source) ..." -ForegroundColor Cyan
    & winget install --id $Id --exact --source winget --accept-package-agreements --accept-source-agreements --silent --disable-interactivity
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        throw "winget failed for $Id (exit $exitCode). See output above."
    }
    $env:Path = (@($env:Path -split ';') + @(
        [Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';'
        [Environment]::GetEnvironmentVariable('Path', 'User') -split ';'
    ) | Where-Object { $_ } | Select-Object -Unique) -join ';'
}
