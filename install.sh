#!/usr/bin/env bash
# Minimal Hyprland + Quickshell Arch Linux Post-Install Script

set -e

REPO_URL="https://github.com/livinwamer/archlinux.git"
TEMP_DIR="/tmp/dotfiles-repo"

echo "==> Updating system package database..."
sudo pacman -Syu --noconfirm

# 1. Essential Desktop Packages & Build Tools
echo "==> Installing bare minimum desktop packages..."
sudo pacman -S --needed --noconfirm \
    waybar \
    hyprpolkitagent \
    gnome-disk-utility \
    nautilus \
    rofi-wayland \
    dunst \
    pavucontrol \
    blueman \
    nm-connection-editor \
    hyprshot \
    ddcutil \
    nwg-look \
    xdg-desktop-portal-hyprland \
    ttf-jetbrains-mono-nerd \
    noto-fonts \
    noto-fonts-emoji \
    git \
    fastfetch \
    mpv \
    awww \
    base-devel

# 2. Build & Install yay (AUR Helper)
if ! command -v yay &> /dev/null; then
    echo "==> Installing 'yay' AUR helper..."
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    cd /tmp/yay
    makepkg -si --noconfirm
    cd ~
    rm -rf /tmp/yay
fi

# 3. Install waypaper via yay
echo "==> Installing waypaper from AUR..."
yay -S --needed --noconfirm waypaper

# 4. Clone Dotfiles Repository
echo "==> Fetching dotfiles from GitHub..."
rm -rf "$TEMP_DIR"
git clone "$REPO_URL" "$TEMP_DIR"

# 5. Deploy Config Directories to ~/.config/
echo "==> Syncing configurations..."
mkdir -p "$HOME/.config"

CONFIG_FOLDERS=("dunst" "fastfetch" "hypr" "kitty" "mpv" "quickshell" "rofi" "waybar")

for folder in "${CONFIG_FOLDERS[@]}"; do
    if [ -d "$TEMP_DIR/config/$folder" ]; then
        echo " -> Deploying $folder..."
        rm -rf "$HOME/.config/$folder"
        cp -r "$TEMP_DIR/config/$folder" "$HOME/.config/"
    fi
done

# Cleanup
rm -rf "$TEMP_DIR"

echo "==> Setup complete! Log out and start Hyprland."
