#!/usr/bin/env bash
#
# install.sh — bootstrap dotfiles on a fresh machine
#
# Installs zsh, Oh My Zsh, Powerlevel10k, GNU Stow, clones this repo
# (if not already present) and symlinks every package into place.
#
# Usage:
#   ./install.sh
#
set -euo pipefail

DOTFILES_REPO="https://github.com/Tewodros-Tilahun-01/dotfiles.git"
DOTFILES_DIR="$HOME/dotfiles"
PACKAGES=(zsh vscode)

info()  { printf '\n\033[1;34m==>\033[0m %s\n' "$1"; }
warn()  { printf '\033[1;33mWARN:\033[0m %s\n' "$1"; }
err()   { printf '\033[1;31mERROR:\033[0m %s\n' "$1" >&2; }

# ---------------------------------------------------------------------------
# 1. Install zsh
# ---------------------------------------------------------------------------
install_zsh() {
    if command -v zsh >/dev/null 2>&1; then
        info "zsh already installed ($(zsh --version))"
        return
    fi

    info "Installing zsh"
    if command -v apt >/dev/null 2>&1; then
        sudo apt update && sudo apt install -y zsh
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y zsh
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm zsh
    elif command -v brew >/dev/null 2>&1; then
        brew install zsh
    else
        err "No supported package manager found (apt/dnf/pacman/brew). Install zsh manually."
        exit 1
    fi
}

set_default_shell() {
    local zsh_path
    zsh_path="$(command -v zsh)"
    if [ "${SHELL:-}" = "$zsh_path" ]; then
        info "zsh is already the default shell"
        return
    fi
    info "Setting zsh as default shell (you may be prompted for your password)"
    chsh -s "$zsh_path" || warn "chsh failed — set your default shell to zsh manually later"
}

# ---------------------------------------------------------------------------
# 2. Oh My Zsh
# ---------------------------------------------------------------------------
install_omz() {
    if [ -d "$HOME/.oh-my-zsh" ]; then
        info "Oh My Zsh already installed"
        return
    fi
    info "Installing Oh My Zsh"
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
}

# ---------------------------------------------------------------------------
# 3. Powerlevel10k
# ---------------------------------------------------------------------------
install_p10k() {
    local p10k_dir="$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
    if [ -d "$p10k_dir" ]; then
        info "Powerlevel10k already installed"
        return
    fi
    info "Installing Powerlevel10k"
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
}

# ---------------------------------------------------------------------------
# 4. GNU Stow
# ---------------------------------------------------------------------------
install_stow() {
    if command -v stow >/dev/null 2>&1; then
        info "stow already installed"
        return
    fi
    info "Installing GNU Stow"
    if command -v apt >/dev/null 2>&1; then
        sudo apt install -y stow
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y stow
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm stow
    elif command -v brew >/dev/null 2>&1; then
        brew install stow
    else
        err "No supported package manager found. Install GNU Stow manually."
        exit 1
    fi
}

# ---------------------------------------------------------------------------
# 5. Clone dotfiles repo (skip if script is already running from inside it)
# ---------------------------------------------------------------------------
clone_dotfiles() {
    if [ -d "$DOTFILES_DIR/.git" ]; then
        info "Dotfiles repo already present at $DOTFILES_DIR"
        return
    fi
    info "Cloning dotfiles repo into $DOTFILES_DIR"
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
}

# ---------------------------------------------------------------------------
# 6. Stow each package, backing up any real file already in the way
# ---------------------------------------------------------------------------
stow_packages() {
    cd "$DOTFILES_DIR"
    for pkg in "${PACKAGES[@]}"; do
        if [ ! -d "$pkg" ]; then
            warn "Package '$pkg' not found in $DOTFILES_DIR, skipping"
            continue
        fi

        info "Stowing '$pkg'"
        if ! stow "$pkg" 2>/tmp/stow_err; then
            if grep -q "existing target is" /tmp/stow_err; then
                warn "Conflict detected for '$pkg' — backing up conflicting files to *.bak and retrying"
                # Find conflicting targets from stow's own error output and back them up
                grep "existing target is" /tmp/stow_err | sed -E 's/.*target is (neither a link nor a directory): //' | while read -r rel; do
                    target="$HOME/$rel"
                    if [ -e "$target" ] && [ ! -L "$target" ]; then
                        mv "$target" "$target.bak"
                        warn "Backed up $target -> $target.bak"
                    fi
                done
                stow "$pkg"
            else
                cat /tmp/stow_err
                err "Failed to stow '$pkg'"
                exit 1
            fi
        fi
        rm -f /tmp/stow_err
    done
}

# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------
main() {
    install_zsh
    set_default_shell
    install_omz
    install_p10k
    install_stow
    clone_dotfiles
    stow_packages

    info "Done. Restart your terminal (or run 'exec zsh') to pick up the new config."
}

main "$@"