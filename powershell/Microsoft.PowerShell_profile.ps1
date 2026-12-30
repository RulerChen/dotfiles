# encoding, native tools print UTF-8 but the console defaults to the system code page
[Console]::InputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

# the rest is only useful at an interactive prompt
if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { return }

# history and key bindings
Set-PSReadLineOption -EditMode Emacs -BellStyle None
Set-PSReadLineOption -MaximumHistoryCount 50000 -HistoryNoDuplicates -HistorySearchCursorMovesToEnd
Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView
Set-PSReadLineOption -AddToHistoryHandler {
    param($line)
    if ($line -match '^\s') { return $false }
    [Microsoft.PowerShell.PSConsoleReadLine]::GetDefaultAddToHistoryOption($line)
}
Set-PSReadLineKeyHandler -Chord UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord Ctrl+RightArrow -Function ForwardWord
Set-PSReadLineKeyHandler -Chord Ctrl+LeftArrow -Function BackwardWord
Set-PSReadLineKeyHandler -Chord Ctrl+w -Function BackwardKillWord

# aliases, ls stays Get-ChildItem because scripts and pipelines rely on its objects
function l { eza -laa @args }
function ll { eza -l @args }
function la { eza -la @args }

# fzf
$env:FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'
$env:FZF_CTRL_T_COMMAND = $env:FZF_DEFAULT_COMMAND
$env:FZF_CTRL_T_OPTS = '--preview "bat --color=always --style=numbers --line-range=:200 {}"'
$env:FZF_ALT_C_COMMAND = 'fd --type d --hidden --exclude .git'
Import-Module PSFzf
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r' -PSReadlineChordSetLocation 'Alt+c'
Set-PSReadLineKeyHandler -Chord Tab -ScriptBlock { Invoke-FzfTabCompletion }

# chocolatey completion
if ($env:ChocolateyInstall) {
    Import-Module "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1" -ErrorAction Ignore
}

# terminal title and current directory, OSC 9;9 lets Windows Terminal open new panes in the same directory
function Invoke-Starship-PreCommand {
    if ($PWD.Provider.Name -ne 'FileSystem') { return }
    $title = $PWD.ProviderPath.Replace($HOME, '~')
    if ($title.Length -gt 15) { $title = '..' + $title.Substring($title.Length - 13) }
    $Host.UI.RawUI.WindowTitle = $title
    $Host.UI.Write("`e]9;9;`"$($PWD.ProviderPath)`"`e\")
}

# prompt, zoxide wraps the prompt so it must load after starship
$env:STARSHIP_CONFIG = "$PSScriptRoot\..\zsh\starship.toml"
Invoke-Expression (&starship init powershell)
Invoke-Expression (& { zoxide init powershell | Out-String })
