param([Parameter(Mandatory)][version]$BundledVersion)

$ErrorActionPreference = 'Stop'
$installedFile = Join-Path $env:LOCALAPPDATA 'Powerset\installed-version.txt'
$installed = $null
if (-not (Test-Path -LiteralPath $installedFile) -or
    -not [version]::TryParse((Get-Content -LiteralPath $installedFile -Raw).Trim(), [ref]$installed) -or
    $BundledVersion -gt $installed) {
    exit 0
}

Add-Type -AssemblyName System.Windows.Forms
function Show-UpdateMessage {
    param([string]$Message, [switch]$Confirm)
    $buttons = if ($Confirm) { 'YesNo' } else { 'OK' }
    $defaultButton = if ($Confirm) { 'Button2' } else { 'Button1' }
    [System.Windows.Forms.MessageBox]::Show($Message, 'Powerset Setup', $buttons, 'Information', $defaultButton)
}

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $repository = 'https://github.com/kimdeokha-project/Powerset'
    $response = Invoke-WebRequest "$repository/releases/latest" -Method Head -UseBasicParsing -TimeoutSec 20
    $releaseUrl = $response.BaseResponse.ResponseUri.AbsoluteUri
    if ($releaseUrl -notmatch "^$([regex]::Escape($repository))/releases/tag/v(\d+\.\d+\.\d+)$") {
        throw 'GitHub did not return a valid Powerset release version.'
    }
    $latest = [version]$Matches[1]
    if ($latest -le $installed) {
        Show-UpdateMessage "Powerset v$installed is up to date." | Out-Null
        exit 10
    }

    if ((Show-UpdateMessage "Update Powerset from v$installed to v$latest?" -Confirm) -ne 'Yes') { exit 10 }
    $download = Join-Path $env:TEMP "Powerset-Setup-v$latest-$([guid]::NewGuid()).exe"
    Invoke-WebRequest "$repository/releases/download/v$latest/Powerset-Setup.exe" `
        -UseBasicParsing -TimeoutSec 120 -OutFile $download
    Start-Process -FilePath $download
} catch {
    Show-UpdateMessage "Powerset could not check for or install an update.`n`n$($_.Exception.Message)" | Out-Null
}
exit 10
