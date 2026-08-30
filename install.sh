#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Directories definition
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SOURCE="$SCRIPT_DIR/config"
TARGET_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)"

echo "==> Starting Arch Linux Config Deployment"

# Check if config folder exists in repository
if [ ! -d "$CONFIG_SOURCE" ]; then
    echo "Error: Directory $CONFIG_SOURCE does not exist!"
    exit 1
fi

# Create target directory if it doesn't exist
mkdir -p "$TARGET_DIR"

# Backup existing configs to avoid overwriting active setups
echo "==> Backing up existing configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"

for folder in "$CONFIG_SOURCE"/*; do
    folder_name=$(basename "$folder")
    if [ -d "$TARGET_DIR/$folder_name" ]; then
        echo "  - Backing up $folder_name"
        mv "$TARGET_DIR/$folder_name" "$BACKUP_DIR/"
    fi
done

# Copy new config folders
echo "==> Copying dotfiles into $TARGET_DIR..."
cp -r "$CONFIG_SOURCE"/* "$TARGET_DIR/"

echo "==> Setup complete! Configs copied successfully."
