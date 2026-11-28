#!/usr/bin/env bash

set -e

echo "User: $USER"
echo "Home: $HOME"

# ---- Directories
echo "📁 Creating standard directories..."
mkdir -p ~/Documents ~/Downloads ~/Music ~/Pictures/Screenshots ~/Videos
mkdir -p ~/Projects/go ~/Projects/python ~/Projects/cpp ~/Projects/arch
mkdir -p ~/.local/bin ~/.local/share ~/.config ~/.cache ~/.local/state
echo "✅ Directories created"

# ---- Yay Install
if ! command -v yay &>/dev/null; then
  echo "AUR: Installing 'yay' dependency manager..."
  sudo pacman -S --needed --noconfirm base-devel git
  (
    rm -rf /tmp/yay-build
    mkdir -p /tmp/yay-build
    cd /tmp/yay-build
    git clone https://archlinux.orgy/yay.git .
    makepkg -si --noconfirm
  )
  rm -rf /tmp/yay-build
fi

# ---- GitHub Auth (run before Git config so we can pull name/email from GH if needed)
echo "🔑 Logging into GitHub..."
if ! gh auth status &>/dev/null; then
  echo "Please authenticate with GitHub:"
  gh auth login -s user:email || true
else
  echo "✅ Already logged in to GitHub"
  gh auth refresh -s user:email &>/dev/null || true
fi
gh auth setup-git &>/dev/null || true

# ---- Git Config (Env -> Existing Git Config -> GitHub API -> Interactive Prompt)
echo "🔧 Configuring Git..."
GIT_NAME="${GIT_NAME:-$(git config --global user.name || true)}"
GIT_EMAIL="${GIT_EMAIL:-$(git config --global user.email || true)}"

if [ -z "$GIT_NAME" ] && gh auth status &>/dev/null; then
  GIT_NAME=$(gh api user --jq '.name // .login' 2>/dev/null || true)
fi

if [ -z "$GIT_EMAIL" ] && gh auth status &>/dev/null; then
  GIT_EMAIL=$(gh api user/emails --jq '[.[] | select(.primary == true)][0].email // empty' 2>/dev/null || true)
fi

if [ -z "$GIT_NAME" ]; then
  read -rp "Enter your Git user name: " GIT_NAME
fi

if [ -z "$GIT_EMAIL" ]; then
  read -rp "Enter your Git email: " GIT_EMAIL
fi

git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global core.editor nvim
git config --global pull.rebase false
echo "✅ Git configured as: $GIT_NAME <$GIT_EMAIL>"

# ---- GTK themes
echo "🎨 Applying GTK dark theme..."
if command -v gsettings &>/dev/null; then
  gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
fi

# ---- Zsh
echo "🖥️  Setting up Zsh..."
if [ "$SHELL" != "$(which zsh)" ]; then
  sudo chsh -s "$(which zsh)" "$USER"
  echo "✅ Default shell changed to zsh (will apply after logout)"
else
  echo "✅ Zsh is already your default shell"
fi

# ---- Loom
echo "📦 Cloning Loom..."
if [ "$GIT_EMAIL" = "kashiftaha976@gmail.com" ]; then
  LOOM_REPO="https://github.com/Loom-V2/Loom-paid"
  echo "💎 Using paid Loom repository..."
else
  LOOM_REPO="https://github.com/Taha95-dev/Loom"
  echo "🆓 Using standard Loom repository..."
fi

if [ ! -d "$HOME/Projects/Loom" ]; then
  git clone "$LOOM_REPO" "$HOME/Projects/Loom"
else
  echo "✅ Loom already cloned"
fi

echo "🔨 Building Loom..."
(
  cd "$HOME/Projects/Loom"
  go build -o loom
  sudo cp loom /usr/local/bin/
)
loom version || echo "⚠️  loom binary built but couldn't execute display version"

# ---- Nvim
echo "📝 Initializing Neovim Ecosystem..."
nvim --headless "+Lazy! sync" +qa || true
echo "🌳 Installing Tree-sitter parsers and LSP Engines via Mason..."
nvim --headless -c "MasonInstall clangd" -c "qa" || true
nvim --headless -c "TSInstallSync c cpp lua" -c "qa" || true

# ---- Verify
echo "🔍 Verifying setup..."
for f in "$HOME/.zshrc" "$HOME/.config/nvim/init.lua" "$HOME/.editorconfig" "$HOME/.config/gtk-3.0"; do
  if [ -e "$f" ]; then
    echo "  ✅ $f"
  else
    echo "  ❌ $f missing"
  fi
done

