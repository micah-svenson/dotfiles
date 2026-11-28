#!/bin/bash
set -euo pipefail

# macOS Bootstrap Script
echo "🍎 Starting macOS bootstrap..."

# Check if Homebrew is installed
if ! command -v brew &>/dev/null; then
  echo "📦 Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Add Homebrew to PATH
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >>~/.zprofile
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Install essential development tools
echo "🔧 Installing development tools..."
brew install --formula \
  git \
  chezmoi \
  ripgrep \
  fzf \
  git-delta \
  neovim \
  curl \
  wget \
  jq \
  tree \
  htop \
  tmux \
  gh \
  colima \
  docker \
  docker-compose

# Work-only CLI tools (skipped on personal machines)
if [ "${IS_WORK:-0}" = "1" ]; then
  echo "🔧 Installing work tools..."
  brew install --formula \
    glab        # GitLab CLI — primary remote host at work
fi

# Install GUI applications
echo "🖥️  Installing GUI applications..."
# Using || true to ignore failures for casks that may already be installed

# Casks installed on every Mac (work and personal)
CASKS=(
  iterm2
  visual-studio-code
)

# Personal-only casks (skipped on work machines via IS_WORK=1)
if [ "${IS_WORK:-0}" != "1" ]; then
  CASKS+=(
    cursor
    obsidian
    bitwarden
    karabiner-elements
    google-chrome
  )
fi

brew install --cask "${CASKS[@]}" || true

# Install oh-my-zsh if not already installed
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "🐚 Installing oh-my-zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# Set zsh as default shell
if [ "$SHELL" != "$(which zsh)" ]; then
  echo "🐚 Setting zsh as default shell..."
  chsh -s "$(which zsh)" || echo "⚠️  Could not change default shell automatically (run manually: chsh -s $(which zsh))"
fi

# Install nvm (Node Version Manager)
if [ ! -d "$HOME/.nvm" ]; then
  echo "📦 Installing nvm..."
  NVM_VERSION=$(curl -s https://api.github.com/repos/nvm-sh/nvm/releases/latest | jq -r '.tag_name')
  curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash
else
  echo "nvm already installed, skipping..."
fi

# Install lazygit
echo "📦 Installing lazygit..."
brew install lazygit

echo "✅ macOS bootstrap complete!"
echo "🔄 Please restart your terminal and run 'chezmoi apply' to configure dotfiles."

