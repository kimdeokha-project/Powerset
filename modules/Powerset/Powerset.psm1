function powerset {
    switch ($args[0]) {
        { $_ -in $null, 'help', '--help', '-h' } {
            @'
powerset — Windows development environment

  powerset --help   Show this help
  powerset keys     Show configured Windows Terminal shortcuts
  powerset doctor   Check whether required commands are available

Install-Powerset.cmd sets up a new computer.
Update-Powerset.cmd applies the latest settings from an extracted powerset ZIP.
'@
        }
        'keys' {
            $path = & (Join-Path $PSScriptRoot 'Get-TerminalSettingsPath.ps1')
            if (-not $path) { throw 'Windows Terminal settings are missing. Run Install-Powerset.cmd first.' }

            $settings = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
            foreach ($binding in ($settings.keybindings | Where-Object id -Like 'User.*')) {
                $action = $settings.actions | Where-Object id -EQ $binding.id | Select-Object -First 1
                $label = $action.name
                if (-not $label) { $label = $binding.id.Substring(5) -creplace '(?<=\p{Ll})(?=\p{Lu})', ' ' }
                [pscustomobject]@{ Shortcut = $binding.keys; Action = $label }
            }
        }
        'doctor' {
            foreach ($name in 'pwsh', 'winget', 'git', 'oh-my-posh', 'yazi', 'eza', 'zoxide', 'nvim', 'tree-sitter', 'npm.cmd') {
                $command = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
                [pscustomobject]@{ Command = $name; Status = if ($command) { 'OK' } else { 'Missing' } }
            }
        }
        default { throw "Unknown powerset command '$($args[0])'. Run powerset --help." }
    }
}

Export-ModuleMember -Function powerset
