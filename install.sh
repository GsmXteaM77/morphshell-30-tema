#!/data/data/com.termux/files/usr/bin/bash
set -e

RED='\033[1;31m'
GREEN='\033[1;32m'
CYAN='\033[1;36m'
RESET='\033[0m'

clear
echo -e "${CYAN}
   __  ___              __   ______       ____
  /  |/  /__  _______  / /  / __/ /  ___ / / /
 / /|_/ / _ \/ __/ _ \/ _ \_\ \/ _ \/ -_) / /
/_/  /_/\___/_/ / .__/_//_/___/_//_/\__/_/_/
               /_/
${RESET}"

echo -e "${GREEN}
MorphShell 30 Tema by GsmXteaM (CrackMe)
30 banner acak, 30 motto Indonesia,
efek animasi tte, info dinamis, dan
warna prompt mengikuti tema.
${RESET}"

rm -rf $PREFIX/etc/motd
DEPS=(git tte fish eza bat starship)

echo -e "${CYAN}[*] Checking dependencies...${RESET}"
for p in "${DEPS[@]}"; do
  if ! command -v "$p" >/dev/null 2>&1; then
    echo -e "${GREEN}[+] Installing $p${RESET}"
    apt install -y "$p"
  fi
done

# Pakai assets lokal kalau install.sh dijalankan dari hasil git clone,
# kalau tidak, clone repo ini dulu.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$SCRIPT_DIR/assets" ]; then
  ASSETS="$SCRIPT_DIR/assets"
else
  TMPDIR="${TMPDIR:-/tmp}"
  DIR="$TMPDIR/morphshell-30-tema"
  rm -rf "$DIR"
  echo -e "${CYAN}[*] Cloning morphshell-30-tema...${RESET}"
  git clone -q https://github.com/GsmXteaM77/morphshell-30-tema "$DIR"
  ASSETS="$DIR/assets"
fi

if [ "$(basename "$SHELL")" != "fish" ]; then
  echo -e "${GREEN}[*] Switching shell to fish${RESET}"
fi
chsh -s fish

read -rp "Enter prompt name [CrackMe]: " NAME
NAME="${NAME:-CrackMe}"

mkdir -p ~/.config/fish ~/.config ~/.termux

# config.fish versi 30 tema (nama prompt dan salam mengikuti $NAME)
sed "s/CrackMe/$NAME/g" "$ASSETS/config.fish" > ~/.config/fish/config.fish
cp "$ASSETS/colors.properties" ~/.termux

# font.ttf adalah file binary, diambil dari repo MorphShell asli
if [ -f "$ASSETS/font.ttf" ]; then
  cp "$ASSETS/font.ttf" ~/.termux
else
  echo -e "${CYAN}[*] Downloading font...${RESET}"
  curl -fsSL -o ~/.termux/font.ttf https://raw.githubusercontent.com/termuxvoid/MorphShell/main/assets/font.ttf || true
fi

sed "s/user-name/$NAME/g" "$ASSETS/starship.toml" > ~/.config/starship.toml
sed "s/user-name/$NAME/g" "$ASSETS/motd" > ~/.config/morphshell

echo -e "${GREEN}[✓] MorphShell 30 Tema installed. Restart Termux.${RESET}"
