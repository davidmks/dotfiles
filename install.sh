#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

echo "==> Configuring git filters"
# Removes work-specific auto-mode rules from claude/settings.json on commit. See .gitattributes.
git -C "$DOTFILES" config filter.strip-automode.clean "jq 'del(.autoMode)'"
git -C "$DOTFILES" config filter.strip-automode.smudge cat
git -C "$DOTFILES" config filter.strip-automode.required true

echo "==> Configuring git hooks"
# githooks/pre-commit blocks commits that contain secrets.
git -C "$DOTFILES" config core.hooksPath githooks

link() {
  local src="$DOTFILES/$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    echo "backing up $dst -> $dst.bak"
    mv "$dst" "$dst.bak"
  fi
  ln -sf "$src" "$dst"
  echo "linked $dst -> $src"
}

echo "==> Symlinking dotfiles"
link .gitconfig ~/.gitconfig
link .gitignore_global ~/.gitignore_global
link .zshrc ~/.zshrc
link .zprofile ~/.zprofile
link .tmux.conf ~/.tmux.conf
link ghostty/config ~/.config/ghostty/config
link gh/config.yml ~/.config/gh/config.yml
link sarj/config.toml ~/.config/sarj/config.toml
link tmux-sessionizer/tmux-sessionizer.conf ~/.config/tmux-sessionizer/tmux-sessionizer.conf
link claude/CLAUDE.md ~/.claude/CLAUDE.md
link claude/settings.json ~/.claude/settings.json
link claude/hooks ~/.claude/hooks

echo "==> Neovim config"
NVIM_CONFIG=~/.config/nvim
if [ -d "$NVIM_CONFIG" ]; then
  echo "$NVIM_CONFIG already exists, leaving it alone"
else
  git clone git@github.com:davidmks/nvim-config.git "$NVIM_CONFIG"
fi

echo "==> tmux plugin manager"
TPM_DIR=~/.tmux/plugins/tpm
if [ -d "$TPM_DIR" ]; then
  echo "$TPM_DIR already exists, leaving it alone"
else
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi
"$TPM_DIR/bin/install_plugins"

if command -v brew &>/dev/null; then
  echo "==> Installing Homebrew packages"
  brew trust davidmks/tap 2>/dev/null || true
  brew bundle --file="$DOTFILES/Brewfile"

  # macOS only grants notification permission to apps in ~/Applications, not in the Homebrew cellar.
  notifier_source="$(brew --prefix terminal-notifier)/terminal-notifier.app"
  notifier_app=~/Applications/terminal-notifier.app
  if ! diff -q "$notifier_source/Contents/Info.plist" "$notifier_app/Contents/Info.plist" &>/dev/null; then
    echo "==> Copying terminal-notifier.app to ~/Applications"
    mkdir -p ~/Applications
    rm -rf "$notifier_app"
    cp -R "$notifier_source" ~/Applications/
    echo "Allow its notifications once: open -a $notifier_app --args -message test"
  fi
else
  echo "==> Homebrew not found, skipping brew bundle"
fi

if [ ! -f ~/.gitconfig.local ]; then
  echo "==> No ~/.gitconfig.local: git has no name or email yet. Create it with:"
  echo "    git config --file ~/.gitconfig.local user.name \"Your Name\""
  echo "    git config --file ~/.gitconfig.local user.email you@example.com"
fi

echo "==> Done"
