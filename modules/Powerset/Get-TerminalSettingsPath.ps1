param([switch]$Initialize)

$stable = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
$preview = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json'
$unpackaged = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'

foreach ($candidate in $stable, $preview, $unpackaged) {
    if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
}
if (-not $Initialize) { return }

# A new Terminal installation may not have created settings.json yet.
if (Get-AppxPackage -Name Microsoft.WindowsTerminal) {
    $path = $stable
} elseif (Get-AppxPackage -Name Microsoft.WindowsTerminalPreview) {
    $path = $preview
} elseif (Get-Command wt.exe -ErrorAction SilentlyContinue) {
    $path = $unpackaged
} else {
    throw 'Windows Terminal is missing. Run Install-Powerset.cmd first.'
}

New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null
if (-not (Test-Path -LiteralPath $path)) {
    # The generated Windows Terminal profile for the preferred PowerShell 7.
    New-Item -ItemType File -Path $path -Value '{"defaultProfile":"{574e775e-4f2a-5b96-ac1e-a2962a402336}"}' | Out-Null
}
return $path
