# Wird von ./install per `brew bundle` eingespielt (macOS und Linux/WSL).
# Sprachen/Runtimes (node, java, go, bun ...) kommen NICHT hierher, sondern aus mise/config.toml.

# --- Shell & Terminal ---
# zsh: macOS bringt eins mit, unter Linux kommt es per apt/dnf/pacman (./install), damit `chsh` es akzeptiert
brew "tmux"
brew "git"
brew "gh"
brew "mise"          # ersetzt asdf, nvm und Volta
brew "python"        # wird von Dotbot (./install) benötigt

# --- Neovim (LazyVim) ---
brew "neovim"        # LazyVim braucht >= 0.11.2
brew "tree-sitter-cli" # seit LazyVim 15 zum Installieren der Parser erforderlich
brew "ripgrep"
brew "fd"
brew "fzf"
brew "lazygit"
brew "curl"
brew "wget"
brew "unzip"

# --- Allgemeine CLI-Tools ---
brew "jq"
brew "gnupg"

# --- Nur macOS (GUI-Apps) ---
if OS.mac?
  cask "iterm2"
  cask "font-jetbrains-mono-nerd-font"
  cask "visual-studio-code"
  cask "intellij-idea"
  cask "brave-browser"
  cask "keepassxc"
  cask "signal"
  cask "slack"
  cask "spotify"
  cask "insomnia"
  cask "rancher"
end
