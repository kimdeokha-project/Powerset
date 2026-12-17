$ErrorActionPreference = 'Stop'
$face = 'Cascadia Code NF'
$size = 11
$registry = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
$fontDirectory = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$styles = [ordered]@{ Regular = 'Regular'; Bold = 'Bold'; Italic = 'Italic'; BoldItalic = 'Bold Italic' }
$fontKey = Get-Item -LiteralPath $registry -ErrorAction SilentlyContinue
$missing = @($styles.Keys | Where-Object {
    $file = Join-Path $fontDirectory "CascadiaCodeNF-$_.ttf"
    $registered = if ($fontKey) { $fontKey.GetValue("$face $($styles[$_]) (TrueType)") }
    $registered -ne $file -or -not (Test-Path -LiteralPath $file)
})

if ($missing.Count) {
    Add-Type -Namespace Powerset -Name FontRegistration -MemberDefinition @'
    [DllImport("gdi32.dll", CharSet = CharSet.Unicode)]
    public static extern int AddFontResource(string fileName);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr SendMessageTimeout(IntPtr window, uint message, UIntPtr wParam,
        IntPtr lParam, uint flags, uint timeout, out UIntPtr result);
'@
    $bundled = Join-Path (Split-Path -Parent $PSScriptRoot) 'fonts\CascadiaCodeNF'
    $download = $null
    $archive = $null
    try {
        if (Test-Path -LiteralPath $bundled -PathType Container) {
            Write-Host "Installing bundled $face fonts ..."
        } else {
            Write-Host "Downloading $face fonts ..."
            $download = New-TemporaryFile
            Invoke-WebRequest 'https://github.com/microsoft/cascadia-code/releases/download/v2407.24/CascadiaCode-2407.24.zip' -OutFile $download.FullName
            if ((Get-FileHash -LiteralPath $download.FullName).Hash -ne 'E67A68EE3386DB63F48B9054BD196EA752BC6A4EBB4DF35ADCE6733DA50C8474') {
                throw 'Cascadia Code archive checksum mismatch.'
            }
            $archive = [IO.Compression.ZipFile]::OpenRead($download.FullName)
        }
        New-Item -ItemType Directory -Path $fontDirectory -Force | Out-Null
        if (-not (Test-Path -LiteralPath $registry)) { New-Item -Path $registry | Out-Null }
        foreach ($style in $missing) {
            $name = "CascadiaCodeNF-$style.ttf"
            $file = Join-Path $fontDirectory $name
            if (-not (Test-Path -LiteralPath $file)) {
                if ($archive) {
                    [IO.Compression.ZipFileExtensions]::ExtractToFile($archive.GetEntry("ttf/static/$name"), $file)
                } else {
                    Copy-Item -LiteralPath (Join-Path $bundled $name) -Destination $file
                }
            }
            if ([Powerset.FontRegistration]::AddFontResource($file) -eq 0) {
                throw "Windows could not load $face ($style) from '$file'."
            }
            New-ItemProperty -LiteralPath $registry -Name "$face $($styles[$style]) (TrueType)" -Value $file -PropertyType String -Force | Out-Null
        }
        # Notify running Windows applications that the session font table changed.
        $result = [UIntPtr]::Zero
        [Powerset.FontRegistration]::SendMessageTimeout(
            [IntPtr]0xffff, 0x001D, [UIntPtr]::Zero, [IntPtr]::Zero, 2, 100, [ref]$result) | Out-Null
    } finally {
        if ($archive) { $archive.Dispose() }
        if ($download) { Remove-Item -LiteralPath $download.FullName -Force }
    }
}

$helper = Join-Path (Split-Path -Parent $PSScriptRoot) 'modules\Powerset\Get-TerminalSettingsPath.ps1'
$path = & $helper -Initialize
$settings = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json -AsHashtable
$id = '{574e775e-4f2a-5b96-ac1e-a2962a402336}'
$settings.profiles ??= @{}
$settings.profiles.list ??= @()
$profile = $settings.profiles.list | Where-Object guid -EQ $id | Select-Object -First 1
if (-not $profile) {
    $profile = @{ guid = $id; source = 'Windows.Terminal.PowershellCore' }
    $settings.profiles.list += $profile
}
$profile.font ??= @{}
if ($profile.font.face -ne $face -or $profile.font.size -ne $size) {
    Copy-Item -LiteralPath $path -Destination "$path.$(Get-Date -Format 'yyyyMMdd-HHmmss-fffffff').bak"
    $profile.font.face = $face
    $profile.font.size = $size
    $settings | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $path -Encoding utf8NoBOM
}
Write-Host "$face ($size pt) configured for the Windows Terminal PowerShell profile."
