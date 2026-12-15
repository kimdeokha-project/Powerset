$ErrorActionPreference = 'Stop'

$profilePath = $PROFILE.CurrentUserCurrentHost
$profileDirectory = Split-Path -Parent $profilePath
New-Item -ItemType Directory -Path $profileDirectory -Force | Out-Null

if (Test-Path -LiteralPath $profilePath) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fffffff'
    Copy-Item -LiteralPath $profilePath -Destination "$profilePath.$stamp.bak"
}

$profileContent = @'
# PowerShell 7 profile
$OutputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new()

# Prompt
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    try { oh-my-posh init pwsh --config 'sonicboom_dark' | Invoke-Expression } catch { Write-Warning "Oh My Posh setup failed: $_" }
}

# Line editing and history suggestions
if (Get-Module PSReadLine -ListAvailable) {
    Import-Module PSReadLine
    Set-PSReadLineOption -EditMode Emacs
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Ctrl+r -Function ReverseSearchHistory
    Set-PSReadLineKeyHandler -Key RightArrow -Function ForwardChar

    # Prediction UI requires an interactive terminal with VT output.
    if ($Host.UI.SupportsVirtualTerminal -and -not [Console]::IsOutputRedirected) {
        Set-PSReadLineOption -PredictionSource History
        Set-PSReadLineOption -PredictionViewStyle ListView
    }
}

# Unix-like helpers
function ll { Get-ChildItem -Force @args }
function la { Get-ChildItem -Force @args }
function which {
    param([Parameter(Mandatory)][string]$Command)
    Get-Command $Command
}
function touch {
    param([Parameter(Mandatory)][string]$Path)
    if (Test-Path -LiteralPath $Path) {
        (Get-Item -LiteralPath $Path).LastWriteTime = Get-Date
    } else {
        New-Item -ItemType File -Path $Path | Out-Null
    }
}
function mkcd {
    param([Parameter(Mandatory)][string]$Path)
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    Set-Location -LiteralPath $Path
}
function grep {
    param(
        [Parameter(Mandatory, Position = 0)][string]$Pattern,
        [Parameter(Position = 1)][string]$Path = '*'
    )
    Select-String -Pattern $Pattern -Path $Path
}

# Git shortcuts
function gst { git status @args }
function gaa { git add --all @args }
function gcm { git commit -m @args }
function gco { git checkout @args }
function gcb { git checkout -b @args }
function gp { git push @args }
function gl { git log --oneline --graph --decorate --all @args }

# Utilities
function reload { . $PROFILE }
function profile { code $PROFILE }
function clsall { Clear-Host }
'@

$profileText = if (Test-Path -LiteralPath $profilePath) { Get-Content -LiteralPath $profilePath -Raw } else { '' }
$profileText = $profileText -replace "`r`n", "`n"
$base = $profileContent.TrimEnd() -replace "`r`n", "`n"
$block = "# >>> powerset >>>`n$base`n# <<< powerset <<<"
$pattern = '(?ms)^# >>> powerset >>>\n.*?^# <<< powerset <<<$'
$guardedPrompt = '    try { oh-my-posh init pwsh --config ''sonicboom_dark'' | Invoke-Expression } catch { Write-Warning "Oh My Posh setup failed: $_" }'
$legacyBase = $base.Replace($guardedPrompt, '    oh-my-posh init pwsh --config ''sonicboom_dark'' | Invoke-Expression')
$installedBase = @($base, $legacyBase) | Where-Object {
    $profileText -ceq $_ -or $profileText.StartsWith("$_`n", [StringComparison]::Ordinal)
} | Select-Object -First 1

if ($profileText -match $pattern) {
    $profileText = [regex]::Replace($profileText, $pattern, { $block })
} elseif ($installedBase) {
    # Migrate an unedited profile from a release that did not mark its base settings.
    $profileText = $block + $profileText.Substring($installedBase.Length)
} elseif ($profileText -match '(?m)^# PowerShell 7 profile$') {
    Write-Warning 'The original powerset profile has local edits. Its base settings were preserved.'
    return
} else {
    $profileText = (@($profileText.TrimEnd(), $block) | Where-Object { $_ }) -join "`n`n"
}

Set-Content -LiteralPath $profilePath -Value $profileText.TrimEnd() -Encoding utf8NoBOM
Write-Output "Configured: $profilePath"
