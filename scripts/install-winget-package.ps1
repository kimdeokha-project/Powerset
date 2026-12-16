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
    $reinstall = $env:POWERSET_REINSTALL_PACKAGES -eq '1'
    $listArgs = @('list', '--id', $Id, '--exact', '--source', 'winget',
        '--accept-source-agreements', '--disable-interactivity')
    if (-not $reinstall) {
        $found = & winget @listArgs
        if ($LASTEXITCODE -eq 0 -and (($found | Out-String) -match [regex]::Escape($Id))) {
            Write-Host "Already installed: $Id"
            return
        }
    }
    Write-Host "Ensuring $Id is installed (winget source) ..." -ForegroundColor Cyan
    $installArgs = @('install', '--id', $Id, '--exact', '--source', 'winget',
        '--accept-package-agreements', '--accept-source-agreements', '--silent', '--disable-interactivity')
    if ($reinstall) { $installArgs += '--force' }
    $busyRetries = 8
    $retried = $false
    while ($true) {
        & winget @installArgs
        $exitCode = $LASTEXITCODE
        if ($exitCode -eq 0) { break }
        # An installer can register the package before WinGet reports an error.
        if (-not $reinstall) {
            $found = & winget @listArgs
            if ($LASTEXITCODE -eq 0 -and (($found | Out-String) -match [regex]::Escape($Id))) {
                Write-Host "Installed: $Id"
                $exitCode = 0
                break
            }
        }
        # WinGet maps MSI 1618 to INSTALL_INSTALL_IN_PROGRESS.
        if ($exitCode -in 1618, 0x8A150102) {
            if ($busyRetries -eq 0) { break }
            $busyRetries--
            Write-Warning "Another Windows installation is running. Retrying $Id in 15 seconds ..."
            Start-Sleep -Seconds 15
        } else {
            if ($retried) { break }
            $retried = $true
            Write-Warning "Retrying $Id once ..."
        }
    }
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
