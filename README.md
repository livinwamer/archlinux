
<h3>ℑ 𝔲𝔰𝔢 𝔞𝔯𝔠𝔥 𝔟𝔱𝔴</h3> 
sudo pacman -S github-cli
gh auth login
///
gh repo clone livinwamer/archlinux /tmp/archlinux
cd /tmp/archlinux
chmod +x install.sh
./install.sh
cd ~ && rm -rf /tmp/archlinux
