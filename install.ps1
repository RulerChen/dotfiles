#Requires -Version 7

param(
    [Parameter(ValueFromRemainingArguments)]
    [ValidateSet('packages', 'modules', 'profile')]
    [string[]]$Module = @('packages', 'modules', 'profile')
)

$ErrorActionPreference = 'Stop'

function Install-Packages {
    $ids = @(
        'junegunn.fzf'
        'sharkdp.fd'
        'sharkdp.bat'
        'eza-community.eza'
        'ajeetdsouza.zoxide'
        'Starship.Starship'
    )

    foreach ($id in $ids) {
        winget list --id $id --exact --source winget --accept-source-agreements | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "already installed: $id"
            continue
        }

        winget install --id $id --exact --source winget --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) { throw "winget failed to install $id" }
    }
}

function Install-Modules {
    if (Get-Module -ListAvailable PSFzf) {
        Write-Host 'already installed: PSFzf'
        return
    }

    Install-PSResource PSFzf -TrustRepository
}

function Copy-Config($Source, $Target) {
    if (Test-Path $Target) {
        if ((Get-FileHash $Source).Hash -eq (Get-FileHash $Target).Hash) {
            Write-Host "already up to date: $Target"
            return
        }

        $backup = "$Target.bak.$(Get-Date -Format yyyyMMddHHmmss)"
        Move-Item $Target $backup
        Write-Host "backed up: $backup"
    }

    New-Item (Split-Path $Target) -ItemType Directory -Force | Out-Null
    Copy-Item $Source $Target
    Write-Host "copied: $Target"
}

function Install-Profile {
    $target = $PROFILE.CurrentUserCurrentHost

    Copy-Config "$PSScriptRoot\powershell\Microsoft.PowerShell_profile.ps1" $target
    Copy-Config "$PSScriptRoot\zsh\starship.toml" "$(Split-Path $target)\starship.toml"
}

foreach ($name in $Module) {
    Write-Host "`n==> $name"
    & "Install-$name"
}

Write-Host "`nDone. Open a new terminal."
