$ErrorActionPreference = 'Stop'
function Install-WingetPackage {
    param([Parameter(Mandatory)][string]$Id)
    $failures = Get-Variable -Name powersetFailures -ValueOnly -ErrorAction SilentlyContinue
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        $message = "$Id skipped: WinGet not found. Install or repair Microsoft App Installer."
        if ($null -eq $failures) { throw $message }
        $failures.Add($message)
        Write-Warning $message
        return
    }
    $found = & winget list --id $Id --exact --source winget --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -eq 0 -and (($found | Out-String) -match [regex]::Escape($Id))) {
        Write-Host "Already installed: $Id"
        return
    }
    Write-Host "Ensuring $Id is installed (winget source) ..." -ForegroundColor Cyan
    $installArgs = @('install', '--id', $Id, '--exact', '--source', 'winget',
        '--accept-package-agreements', '--accept-source-agreements', '--silent', '--disable-interactivity')
    & winget @installArgs
    if ($LASTEXITCODE -ne 0) {
        # An installer can register the package before WinGet reports an error.
        $found = & winget list --id $Id --exact --source winget --accept-source-agreements --disable-interactivity
        if ($LASTEXITCODE -eq 0 -and (($found | Out-String) -match [regex]::Escape($Id))) {
            Write-Host "Installed: $Id"
        } else {
            Write-Warning "Retrying $Id once ..."
            & winget @installArgs
        }
    }
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        $message = "WinGet failed for $Id (exit $exitCode)."
        if ($null -eq $failures) { throw $message }
        $failures.Add($message)
        Write-Warning $message
        return
    }
    $env:Path = (@($env:Path -split ';') + @(
        [Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';'
        [Environment]::GetEnvironmentVariable('Path', 'User') -split ';'
    ) | Where-Object { $_ } | Select-Object -Unique) -join ';'
}
