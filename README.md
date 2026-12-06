# Arch + Hyprland Dotfiles Reference (Future PC Migration Guide)

## 1. Snapshot Installed Packages Before Migrating
Run these commands to save your exact official and AUR package lists inside `~/dotfiles`:
```bash
pacman -Qqe > ~/dotfiles/pkglist-official.txt
pacman -Qqm > ~/dotfiles/pkglist-aur.txt
```

## 2. Folder Structure (`GNU Stow`)
Inside `~/dotfiles`, mirror paths relative to `$HOME`:
- `hypr/.config/hypr/` -> Hyprland config, modules (`keybinds.lua`, `autostart.lua`), `hyprlock-glitch.conf`
- `waybar/.config/waybar/` -> Top bar (`config.jsonc`, `style.css`) + Floating Lyrics (`lyrics.jsonc`, `lyrics.css`)
- `kitty/.config/kitty/` -> Terminal config
- `rmpc/.config/rmpc/` -> Music player & lyrics theme
- `scripts/.local/bin/` -> `lock-screen`, `hyprlock-glitch`, `hyprlock-step`, `rofi-*`, `infinite-v2/`
- `assets/.local/share/lock-assets/` -> `truth.webp`, `skull.webp`, `braille_girl.txt`, `braille_main.txt`

## 3. Restore on a New Arch PC
```bash
# 1. Install base tools + packages
sudo pacman -S --needed git stow base-devel
sudo pacman -S --needed - < ~/dotfiles/pkglist-official.txt
yay -S --needed - < ~/dotfiles/pkglist-aur.txt

# 2. Symlink all dotfiles into \$HOME
cd ~/dotfiles
stow hypr waybar kitty rmpc scripts assets

# 3. Enable input group for Infinite Desktop evdev mouse panning
sudo usermod -aG input "\$USER"
```

## 4. Desktop PC Adjustments to Check After Booting
- **Monitor Resolution (`hyprlock-glitch`):** Update `(1920, 1080)` if your new PC monitor is `2560x1440` or `3840x2160`.
- **GPU Drivers (`autostart.lua` / `env`):** Remove laptop-specific Intel/NVIDIA PRIME offload variables if moving to an AMD Radeon or single-GPU desktop setup.
- **Waybar Battery Module:** Hide or remove the battery widget in `waybar/config.jsonc` on a desktop PC.
