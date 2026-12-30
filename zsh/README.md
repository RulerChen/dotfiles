# Zsh Ubuntu

`../install.sh` runs everything below except Docker. Use `../install.sh docker` for Docker.

## Package

```
sudo apt update && sudo apt install -y zsh git gh curl unzip fd-find bat eza zoxide
```

## Zsh

```
chsh -s "$(command -v zsh)"
```

```
git clone --depth=1 https://github.com/Aloxaf/fzf-tab ~/.zsh/plugins/fzf-tab
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/plugins/zsh-autosuggestions
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/plugins/zsh-syntax-highlighting

# update
for p in ~/.zsh/plugins/*; do git -C "$p" pull; done
```

## fzf

```
git clone --depth=1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install --key-bindings --completion --no-update-rc

# update
cd ~/.fzf && git pull && ./install --key-bindings --completion --no-update-rc
```

## fnm

```
curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
```

## uv

```
curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
```

## Go

```
GO_VER=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1) && curl -fLO "https://go.dev/dl/${GO_VER}.linux-amd64.tar.gz" && sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf "${GO_VER}.linux-amd64.tar.gz" && rm "${GO_VER}.linux-amd64.tar.gz"
```

## Starship

```
mkdir -p ~/.local/bin ~/.config
curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin
```

Run in this directory, after everything above is installed, to symlink the configs:

```
../install.sh starship zsh
exec zsh
```

## Docker

```
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc 2>/dev/null | cut -f1)

sudo apt update && sudo apt install -y ca-certificates curl && sudo install -m 0755 -d /etc/apt/keyrings && sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc && sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update && sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo usermod -aG docker $USER
```