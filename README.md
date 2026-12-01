# dotfiles

Persönliche Konfiguration für macOS, Linux und WSL. Ein Befehl richtet einen neuen Rechner ein:

```sh
git clone https://github.com/achimwinter/dotfiles ~/dotfiles
cd ~/dotfiles
./install
```

Das Skript ist idempotent (beliebig oft wiederholbar) und sichert vorhandene Dateien nach
`~/.dotfiles-backup/<zeitstempel>/`, statt sie zu überschreiben.

| Option | Wirkung |
| --- | --- |
| `./install` | alles: Pakete, Shell, Symlinks, Runtimes, Neovim |
| `./install --extras` | zusätzlich `Brewfile.extras` (k8s, terraform, ...) |
| `./install --no-packages` | ohne Homebrew/mise/Neovim-Plugins, nur Shell-Extras + Symlinks |
| `./install --links-only` | nur Symlinks |

Name/E-Mail für git werden beim ersten Lauf abgefragt (oder `GIT_NAME=... GIT_EMAIL=... ./install`)
und in `~/.gitconfig.local` gespeichert, nicht im Repo.

## Was installiert wird

| Schritt | Womit | Datei |
| --- | --- | --- |
| Pakete (macOS + Linux/WSL) | Homebrew | `Brewfile`, `Brewfile.extras` |
| node, java, go, bun | [mise](https://mise.jdx.dev) (ersetzt asdf, nvm, Volta) | `mise/config.toml` |
| Shell | zsh + oh-my-zsh + autosuggestions + syntax-highlighting | `zsh/` |
| Terminal-Multiplexer | tmux + [tpm](https://github.com/tmux-plugins/tpm) | `tmux/tmux.conf` |
| Editor | Neovim + [LazyVim](https://www.lazyvim.org) | `nvim/` |
| Symlinks | [Dotbot](https://github.com/anishathalye/dotbot) (Submodul) | `install.conf.yaml` |

Maschinenspezifisches (Tokens, `KUBECONFIG`, ...) gehört in `~/.zshrc.local` und ist nicht im Repo.

## Neovim

LazyVim mit den Extras TypeScript, JSON, Java, Go, DAP. Alle Extras stehen in `nvim/lua/config/lazy.lua`.
Eigene Anpassungen: `nvim/lua/plugins/` (Java, Debug-Konfigurationen, Explorer).

Mason-Pakete (jdtls, java-debug-adapter, java-test, js-debug-adapter, delve, google-java-format)
und Treesitter-Parser installiert `./install` headless über `nvim/bootstrap.lua`.

### Debugger

| Taste | Aktion |
| --- | --- |
| `F5` / `<leader>dc` | Starten / Fortsetzen |
| `F9` / `<leader>db` | Breakpoint setzen |
| `F10` / `F11` / `F12` | Step over / into / out |
| `<leader>d` | alle weiteren Debug-Kürzel (which-key zeigt die Übersicht) |

* **Java:** Der Debugger startet über jdtls (braucht aktuell **Java 25**, kommt via mise).
  Tests: `<leader>tt` (Klasse), `<leader>tr` (nächste Methode). Zusätzlich ist ein Remote-Attach auf
  `127.0.0.1:5005` vorkonfiguriert. Beim ersten Öffnen eines Projekts braucht jdtls etwas, bis es bereit ist.
  Funktionstest (setzt einen Breakpoint und prüft, dass die Session dort anhält):
  `nvim --headless -c "luafile nvim/verify-java-debug.lua" -c qa` (Exit-Code 0 = OK).
* **JS/TS:** js-debug-adapter, Konfigurationen in `nvim/lua/plugins/dap.lua` (Node, Jest, Chrome).
* **Go:** delve. **Lua:** `one-small-step-for-vimkind` (Extra `dap.nlua`).

## Voraussetzungen

* Linux: `sudo` (für Build-Tools via apt/dnf/pacman), macOS: Xcode Command Line Tools (das Skript stößt die Installation an).
* Eine [Nerd Font](https://www.nerdfonts.com/) im Terminal (macOS wird per Brewfile versorgt).

## Aktualisieren

```sh
git submodule update --init --remote dotbot   # Dotbot
brew update && brew bundle --file=Brewfile    # Pakete
mise upgrade                                  # Runtimes
```
In Neovim: `:Lazy update` (danach `nvim/lazy-lock.json` committen).
