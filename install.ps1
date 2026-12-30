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

# Symlinks need admin rights or Developer Mode on Windows, so $PROFILE is a one-line file that loads the repo version.
function Install-Profile {
    if ($PSScriptRoot.StartsWith('\\')) {
        throw 'Clone this repo to a Windows drive first. Loading the profile from WSL would start WSL with every shell.'
    }

    $loader = ". '$PSScriptRoot\powershell\Microsoft.PowerShell_profile.ps1'"
    $target = $PROFILE.CurrentUserCurrentHost

    if (Test-Path $target) {
        if ((Get-Content $target -Raw).Trim() -eq $loader) {
            Write-Host "already set: $target"
            return
        }

        $backup = "$target.bak.$(Get-Date -Format yyyyMMddHHmmss)"
        Move-Item $target $backup
        Write-Host "backed up: $backup"
    }

    New-Item $target -ItemType File -Value $loader -Force | Out-Null
    Write-Host "created: $target"
}

foreach ($name in $Module) {
    Write-Host "`n==> $name"
    & "Install-$name"
}

Write-Host "`nDone. Open a new terminal."
