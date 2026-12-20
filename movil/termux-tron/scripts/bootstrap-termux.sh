#!/data/data/com.termux/files/usr/bin/bash
# bootstrap Nubia Neo 2 — pegar en Termux (F-Droid, no Play Store)
set -e
pkg update -y && pkg upgrade -y
pkg install -y zsh starship git curl tar patchelf coreutils ca-certificates \
  fzf eza bat zoxide fastfetch python nodejs-lts termux-api openssh
# zimfw + plugins mínimos
export ZIM_HOME="$HOME/.zim"
[ -d "$ZIM_HOME" ] || git clone --depth=1 https://github.com/zimfw/zimfw.git "$ZIM_HOME"
# IA nativa ARM64 (sin proot): OpenCode wrapper + Gemini CLI
npm install -g opencode-termux @google/gemini-cli 2>/dev/null || echo "reintenta npm tras reiniciar Termux"
# shell por defecto
chsh -s zsh
# wake lock para que MyOS no mate sesiones
termux-wake-lock 2>/dev/null || true
mkdir -p ~/.config ~/.termux
echo "OK. Reinicia Termux. Luego: fastfetch && starship explain && opencode --version"
