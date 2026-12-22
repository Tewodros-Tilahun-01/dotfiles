## Setup on a new machine

Run the automated setup script:

```bash
curl -fsSL https://raw.githubusercontent.com/Tewodros-Tilahun-01/dotfiles/main/install.sh | bash
```

Or clone and run locally:

```bash
git clone https://github.com/Tewodros-Tilahun-01/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

The script will:
- Install zsh and set it as default shell
- Install Oh My Zsh and Powerlevel10k theme
- Install GNU Stow
- Symlink all configuration packages (zsh, vscode)

## Removing a package (unlink)

```bash
cd ~/dotfiles
stow -D <tool>
```
