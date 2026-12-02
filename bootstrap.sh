#!/usr/bin/env bash
# Prepares a new Mac for install.sh: installs the Xcode Command Line Tools and
# Homebrew, then runs install.sh. Run it once on a new machine. After that, run
# install.sh directly, for example to apply updates.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

echo "==> Step 1: Xcode Command Line Tools"
if xcode-select -p &>/dev/null; then
  echo "    already installed, skipping"
else
  xcode-select --install
  echo "    installer launched, waiting for it to finish..."
  until xcode-select -p &>/dev/null; do
    sleep 5
  done
fi

echo "==> Step 2: Homebrew"
if command -v brew &>/dev/null; then
  echo "    already installed, skipping"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

echo "==> Step 3: handing off to install.sh"
"$DOTFILES/install.sh"

echo "==> Done"
