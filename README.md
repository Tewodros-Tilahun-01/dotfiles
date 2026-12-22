## Setup on a new machine

```bash
# Install zsh
sudo apt install zsh    # Debian/Ubuntu


# Set zsh as the default shell
chsh -s $(which zsh)

# Install Oh My Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# Install Powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  ~/.oh-my-zsh/custom/themes/powerlevel10k

# Clone this repo
git clone https://github.com/Tewodros-Tilahun-01/dotfiles.git ~/dotfiles
cd ~/dotfiles

# Install stow
sudo apt install stow    # Debian/Ubuntu

# Symlink everything
stow zsh
stow vscode
```

## Removing a package (unlink)

```bash
cd ~/dotfiles
stow -D <tool>
```
