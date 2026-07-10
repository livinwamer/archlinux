#PARTITIONING
lsblk
cfdisk /dev/nvme0n1
1GB EFI SYSTEM
!GB Linux FileSystem

mkfs.fat -F32 /dev/nvme0n1p5
mkfs.ext4 /dev/nvme0n1p6


mount /dev/nvme0n1p6 /mnt
mkdir /mnt/boot
mount /dev/nvme0n1p5 /mnt/boot
/mnt


#YAY_AUR
sudo pacman -S --needed git base-devel
git clone https://aur.archlinux.org/yay-bin.git
cd yay-bin
makepkg -si


#PACKAGES
yay -S google-chrome
sudo pacman -S pavucontrol blueman waybar nautilus rofi satty hyprshot hyprpolkitagent cava fastfetch ttf-jetbrains-mono-nerd gnome-disk-utility waypaper hyprlauncher ddcutil


#Fix_Bangla_Fonts
curl -sSL https://raw.githubusercontent.com/tazihad/bangla-font-fix-linux/main/fonts-bangla-download.sh | sh
curl -sSL https://raw.githubusercontent.com/tazihad/bangla-font-fix-linux/main/bangla-nirmalaui-default.sh | sh

#SDDM_Minimal_Theme
git clone -b main --depth=1 https://github.com/uiriansan/SilentSDDM && cd SilentSDDM && ./install.sh
