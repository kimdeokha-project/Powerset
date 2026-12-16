$ErrorActionPreference = 'Stop'

$repository = 'kimdeokha-project/Powerset'
$api = "https://api.github.com/repos/$repository"
$commit = Invoke-RestMethod "$api/commits/main" -MaximumRetryCount 2
$tree = Invoke-RestMethod "$api/git/trees/$($commit.commit.tree.sha)?recursive=1" -MaximumRetryCount 2
if ($tree.truncated) { throw 'GitHub returned an incomplete Powerset file list.' }

Write-Host "Downloading Powerset files from commit $($commit.sha) ..."
$files = $tree.tree | Where-Object {
    $_.type -eq 'blob' -and $_.path -match '^(install\.ps1$|scripts/|config/|modules/)'
}
foreach ($file in $files) {
    $destination = Join-Path $PSScriptRoot $file.path
    New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
    Write-Host "Downloading $($file.path)"
    $urlPath = ($file.path.Split('/') | ForEach-Object { [Uri]::EscapeDataString($_) }) -join '/'
    Invoke-WebRequest "https://raw.githubusercontent.com/$repository/$($commit.sha)/$urlPath" `
        -OutFile $destination -MaximumRetryCount 2
}
