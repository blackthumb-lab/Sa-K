#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[1/5] Installing base tools (git, stow, base-devel)..."
sudo pacman -S --needed --noconfirm git stow base-devel

echo "[2/5] Installing official packages..."
if [ -f "$DOTFILES_DIR/pkglist-official.txt" ]; then
    sudo pacman -S --needed --noconfirm - < "$DOTFILES_DIR/pkglist-official.txt"
fi

echo "[3/5] Installing yay (if missing) & AUR packages..."
if ! command -v yay >/dev/null 2>&1; then
    git clone https://archlinux.org /tmp/yay-bin
    (cd /tmp/yay-bin && makepkg -si --noconfirm)
    rm -rf /tmp/yay-bin
fi
if [ -f "$DOTFILES_DIR/pkglist-aur.txt" ]; then
    yay -S --needed --noconfirm - < "$DOTFILES_DIR/pkglist-aur.txt"
fi

echo "[4/5] Stowing dotfiles into $HOME..."
mkdir -p ~/.config ~/.local/bin ~/.local/share ~/.cache/hyprlock/anim
cd "$DOTFILES_DIR"
stow --adopt hypr waybar rmpc kitty rofi yazi sptlrx cava-bg starship fastfetch dunst spotdl apps scripts assets
git checkout -- .

echo "[5/5] Enabling input group & building initial CRT lock cache..."
sudo usermod -aG input "$USER"
~/.local/bin/hyprlock-glitch >/dev/null 2>&1 || true

echo "Done! Reboot to load Hyprland, Waybar, Infinite Desktop, and your CRT lock screen."
