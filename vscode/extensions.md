# VSCode extensions

Settings Sync installs the Windows (local) extensions after you sign in. It does not sync extensions installed in WSL, so install the WSL list by hand.

## Windows (local)

| Extension                                      | Name                                      |
| ---------------------------------------------- | ----------------------------------------- |
| `editorconfig.editorconfig`                    | EditorConfig                              |
| `esbenp.prettier-vscode`                       | Prettier                                  |
| `file-icons.file-icons`                        | file-icons                                |
| `james-yu.latex-workshop`                      | LaTeX Workshop                            |
| `mhutchie.git-graph`                           | Git Graph                                 |
| `ms-vscode-remote.remote-containers`           | Dev Containers                            |
| `ms-vscode-remote.remote-ssh`                  | Remote - SSH                              |
| `ms-vscode-remote.remote-ssh-edit`             | Remote - SSH: Editing Configuration Files |
| `ms-vscode-remote.remote-wsl`                  | WSL                                       |
| `ms-vscode-remote.vscode-remote-extensionpack` | Remote Development                        |
| `ms-vscode.cmake-tools`                        | CMake Tools                               |
| `ms-vscode.remote-explorer`                    | Remote Explorer                           |
| `ms-vscode.remote-server`                      | Remote - Tunnels                          |
| `oderwat.indent-rainbow`                       | indent-rainbow                            |

Run in PowerShell:

```powershell
code `
  --install-extension editorconfig.editorconfig `
  --install-extension esbenp.prettier-vscode `
  --install-extension file-icons.file-icons `
  --install-extension james-yu.latex-workshop `
  --install-extension mhutchie.git-graph `
  --install-extension ms-vscode-remote.remote-containers `
  --install-extension ms-vscode-remote.remote-ssh `
  --install-extension ms-vscode-remote.remote-ssh-edit `
  --install-extension ms-vscode-remote.remote-wsl `
  --install-extension ms-vscode-remote.vscode-remote-extensionpack `
  --install-extension ms-vscode.cmake-tools `
  --install-extension ms-vscode.remote-explorer `
  --install-extension ms-vscode.remote-server `
  --install-extension oderwat.indent-rainbow
```

## WSL

| Extension                                         | Name                                 |
| ------------------------------------------------- | ------------------------------------ |
| `charliermarsh.ruff`                              | Ruff                                 |
| `divyanshuagrawal.competitive-programming-helper` | Competitive Programming Helper (cph) |
| `esbenp.prettier-vscode`                          | Prettier                             |
| `golang.go`                                       | Go                                   |
| `llvm-vs-code-extensions.vscode-clangd`           | clangd                               |
| `mhutchie.git-graph`                              | Git Graph                            |
| `ms-python.debugpy`                               | Python Debugger                      |
| `ms-python.python`                                | Python                               |
| `ms-python.vscode-pylance`                        | Pylance                              |
| `ms-python.vscode-python-envs`                    | Python Environments                  |
| `ms-vscode.cmake-tools`                           | CMake Tools                          |
| `ms-vscode.cpptools`                              | C/C++                                |
| `oderwat.indent-rainbow`                          | indent-rainbow                       |
| `oxc.oxc-vscode`                                  | Oxc                                  |
| `shd101wyy.markdown-preview-enhanced`             | Markdown Preview Enhanced            |
| `twxs.cmake`                                      | CMake                                |

Open a WSL window first, then run this in its integrated terminal. The `code` command inside WSL only works from a VSCode terminal.

```bash
code \
  --install-extension charliermarsh.ruff \
  --install-extension divyanshuagrawal.competitive-programming-helper \
  --install-extension esbenp.prettier-vscode \
  --install-extension golang.go \
  --install-extension llvm-vs-code-extensions.vscode-clangd \
  --install-extension mhutchie.git-graph \
  --install-extension ms-python.debugpy \
  --install-extension ms-python.python \
  --install-extension ms-python.vscode-pylance \
  --install-extension ms-python.vscode-python-envs \
  --install-extension ms-vscode.cmake-tools \
  --install-extension ms-vscode.cpptools \
  --install-extension oderwat.indent-rainbow \
  --install-extension oxc.oxc-vscode \
  --install-extension shd101wyy.markdown-preview-enhanced \
  --install-extension twxs.cmake
```

Tools these extensions need in WSL: `sudo apt install clangd` for the clangd extension, and the Go toolchain in `/usr/local/go` for the Go extension. The Go extension installs `gopls` by itself the first time a `.go` file is opened.

Left out on purpose: `ms-vscode.cpptools-extension-pack`, because it would also pull in `ms-vscode.cpptools-themes` (unused, the theme is Monokai) and `ms-vscode.cpp-devtools` (only does something with GitHub Copilot agent mode); and `xaver.clang-format`, because C/C++ formatting now goes through clangd.
