#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_MODULES=(packages git fzf fnm uv go starship zsh)
OPTIONAL_MODULES=(docker clean)

# ---------- helpers ----------

usage() {
  cat <<EOF
Usage: ./install.sh [module...]

Default modules:  ${DEFAULT_MODULES[*]}
Optional modules: ${OPTIONAL_MODULES[*]}

Without arguments, all default modules are installed in order.
EOF
}

link_config() {
  local source="$DOTFILES/$1" target="$2" backup

  if [[ "$(readlink -f "$target")" == "$source" ]]; then
    echo "already linked: $target"
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    backup="$target.bak.$(date +%Y%m%d%H%M%S)"
    mv "$target" "$backup"
    echo "backed up: $backup"
  fi

  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
  echo "linked: $target -> $source"
}

clone_or_update() {
  local url="$1" target="$2"

  if [[ -d "$target/.git" ]]; then
    git -C "$target" pull --ff-only
  else
    git clone --depth=1 "$url" "$target"
  fi
}

# ---------- modules ----------

install_packages() {
  sudo apt-get update
  sudo apt-get install -y zsh git gh curl unzip fd-find bat eza zoxide
}

install_git() {
  link_config git/.gitconfig ~/.gitconfig
}

install_fzf() {
  clone_or_update https://github.com/junegunn/fzf.git ~/.fzf
  ~/.fzf/install --key-bindings --completion --no-update-rc
}

install_fnm() {
  if [[ -x ~/.local/share/fnm/fnm ]]; then
    echo "already installed"
    return
  fi

  curl -fsSL https://fnm.vercel.app/install | bash -s -- --install-dir ~/.local/share/fnm --skip-shell
}

install_uv() {
  if [[ -x ~/.local/bin/uv ]]; then
    echo "already installed"
    return
  fi

  curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
}

install_go() {
  local version archive
  version="$(curl -fsSL 'https://go.dev/VERSION?m=text' | sed -n 1p)"

  if [[ -f /usr/local/go/VERSION && "$(sed -n 1p /usr/local/go/VERSION)" == "$version" ]]; then
    echo "already up to date: $version"
    return
  fi

  archive="$(mktemp)"
  curl -fL "https://go.dev/dl/$version.linux-$(dpkg --print-architecture).tar.gz" -o "$archive"
  sudo rm -rf /usr/local/go
  sudo tar -C /usr/local -xzf "$archive"
  rm "$archive"
}

install_starship() {
  if [[ ! -x ~/.local/bin/starship ]]; then
    mkdir -p ~/.local/bin
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin
  fi

  link_config zsh/starship.toml ~/.config/starship.toml
}

install_zsh() {
  local user zsh_path plugins=~/.zsh/plugins
  user="$(id -un)"
  zsh_path="$(command -v zsh)"

  clone_or_update https://github.com/Aloxaf/fzf-tab "$plugins/fzf-tab"
  clone_or_update https://github.com/zsh-users/zsh-autosuggestions "$plugins/zsh-autosuggestions"
  clone_or_update https://github.com/zsh-users/zsh-syntax-highlighting "$plugins/zsh-syntax-highlighting"

  link_config zsh/.zshrc ~/.zshrc

  if [[ "$(getent passwd "$user" | cut -d: -f7)" != "$zsh_path" ]]; then
    sudo chsh -s "$zsh_path" "$user"
  fi
}

install_docker() {
  local conflicts installed
  conflicts=(docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc)
  mapfile -t installed < <(dpkg --get-selections "${conflicts[@]}" 2>/dev/null | cut -f1)
  if (( ${#installed[@]} > 0 )); then
    sudo apt-get remove -y "${installed[@]}"
  fi

  sudo apt-get update
  sudo apt-get install -y ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

  sudo apt-get update
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo usermod -aG docker "$(id -un)"
}

install_clean() {
  local leftovers answer

  if [[ "$(readlink -f ~/.zshrc)" != "$DOTFILES/zsh/.zshrc" ]]; then
    echo ".zshrc is not linked to this repo yet. Run ./install.sh zsh first." >&2
    return 1
  fi

  shopt -s nullglob
  leftovers=(
    ~/.oh-my-zsh*
    ~/.p10k.zsh*
    ~/.cache/p10k-*
    ~/.zcompdump*
    ~/.zshrc.pre-oh-my-zsh*
    ~/.zshrc.bak.*
    ~/.gitconfig.bak.*
    ~/.config/starship.toml.bak.*
  )
  shopt -u nullglob

  if (( ${#leftovers[@]} == 0 )); then
    echo "nothing to clean"
    return
  fi

  printf '%s\n' "${leftovers[@]}"
  read -r -p "Delete these permanently? [y/N] " answer || true
  if [[ "$answer" != y ]]; then
    echo "skipped"
    return
  fi

  rm -rf -- "${leftovers[@]}"
}

# ---------- main ----------

main() {
  local module modules=("$@")

  if [[ ${1:-} == -h || ${1:-} == --help ]]; then
    usage
    return
  fi

  if (( $# == 0 )); then
    modules=("${DEFAULT_MODULES[@]}")
  fi

  for module in "${modules[@]}"; do
    if [[ " ${DEFAULT_MODULES[*]} ${OPTIONAL_MODULES[*]} " != *" $module "* ]]; then
      echo "Unknown module: $module" >&2
      usage >&2
      exit 1
    fi
  done

  for module in "${modules[@]}"; do
    printf '\n==> %s\n' "$module"
    "install_$module"
  done

  printf '\nDone. Open a new terminal or run: exec zsh\n'
}

main "$@"
