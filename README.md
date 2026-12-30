# Dotfiles

## Install

For Ubuntu:

```
sudo apt update && sudo apt install -y git
git clone https://github.com/RulerChen/dotfiles.git ~/src/dotfiles
~/src/dotfiles/install.sh
```

Install selected modules only:

```
./install.sh zsh starship
./install.sh docker
```

Remove leftovers of old setups (oh-my-zsh, powerlevel10k, config backups). It lists them and asks first:

```
./install.sh clean
```

- Each module is one `install_<module>` function in `install.sh`. Run `./install.sh --help` to list them.
- Configs are symlinked to this repo. Existing files are renamed to `*.bak.<timestamp>`.
- Running it again is safe. It also updates Go, fzf and the zsh plugins.

## Install (Windows)

Run in Windows Terminal:

```powershell
winget install --id Microsoft.PowerShell --exact
winget install --id Git.Git --exact
```

Open a new PowerShell 7 (`pwsh`) tab:

```powershell
git clone https://github.com/RulerChen/dotfiles.git $HOME\src\dotfiles
cd $HOME\src\dotfiles
pwsh -ExecutionPolicy Bypass -File .\install.ps1
```

Install selected modules only (`packages`, `modules`, `profile`):

```powershell
.\install.ps1 profile
```

Remove leftovers of old setups (oh-my-posh, Terminal-Icons, config backups). It lists them and asks first:

```powershell
.\install.ps1 clean
```

- The profile and `starship.toml` are copied to the `$PROFILE` directory. Existing files are renamed to `*.bak.<timestamp>`.
- The repo can be deleted afterwards. To update the configs, pull and run `.\install.ps1 profile` again.
- Running it again is safe. To update the tools, run `winget upgrade`.

## Font

- [Code - OpenMono](https://openmono.com/)
- [Terminal - OpenMono Nerd](https://openmono.com/)
- [Terminal Chinese - LXGW WenKai Mono TC](https://github.com/lxgw/LxgwWenkaiTC)

```json title="settings.json"
{
  "editor.fontFamily": "OpenMono, LXGW WenKai Mono TC, Courier New, monospace",
  "editor.fontSize": 16,
  "editor.fontWeight": "400",
  "editor.fontLigatures": true,
  "terminal.integrated.fontFamily": "OpenMono Nerd, LXGW WenKai Mono TC, Courier New, monospace",
  "terminal.integrated.fontSize": 16
}
```
