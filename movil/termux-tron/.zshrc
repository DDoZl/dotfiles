# .zshrc — Nubia Neo 2 + Tron + Starship (zimfw ligero, sin oh-my-zsh)
# No codificar a mano: terminal + IA diario + wrappers termux-api

# --- zimfw bootstrap ligero ---
ZIM_HOME=${ZDOTDIR:-$HOME}/.zim
if [[ ! -d $ZIM_HOME ]]; then
  git clone --depth=1 https://github.com/zimfw/zimfw.git $ZIM_HOME 2>/dev/null
fi
if [[ -s $ZIM_HOME/init.zsh ]]; then
  zstyle ':zim:zmodule' use 'degit'
  zstyle ':zim' disable-version-check yes
  source $ZIM_HOME/init.zsh
fi
# Módulos mínimos (editar ~/.zimrc si quieres más):
# zmodule zsh-users/zsh-autosuggestions
# zmodule zdharma-continuum/fast-syntax-highlighting
# zmodule Aloxaf/fzf-tab

# --- Starship ---
eval "$(starship init zsh)"

# --- Tron aliases phone-first ---
alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --git'
alias cat='bat --paging=never --style=plain'
alias cd='z'
alias up='pkg update -y && pkg upgrade -y'
alias ff='fastfetch --logo small'

# --- fzf + zoxide ---
eval "$(zoxide init zsh)" 2>/dev/null
export FZF_DEFAULT_OPTS='--height=40% --reverse --border --color=fg:#C6E7FF,bg:#0A0E14,hl:#00E5FF,fg+:#F8F8F2,bg+:#1A2B3C,hl+:#FF6A00,pointer:#00E5FF'

# --- Historial táctil grande ---
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS SHARE_HISTORY

# --- IA uso diario (nativo ARM64, sin proot) ---
# Keys en ~/.env chmod 600, nunca en repo. Ejemplo:
# GEMINI_API_KEY=...  ANTHROPIC_API_KEY=...  OPENCODE_API_KEY=...
[[ -f ~/.env ]] && set -a && source ~/.env && set +a

# Pregunta rápida a Gemini con voz + notificación (requiere termux-api):
ask() {
  [ -z "$1" ] && { echo "uso: ask \"texto\""; return 1; }
  local r
  r=$(curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$GEMINI_API_KEY" \
    -H 'Content-Type: application/json' \
    -d "{\"contents\":[{\"parts\":[{\"text\":\"$1\"}]}]}" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['candidates'][0]['content']['parts'][0]['text'])" 2>/dev/null)
  echo "$r"
  termux-tts-speak "$r" 2>/dev/null
  termux-notification --title "◈ Gemini" --content "$r" 2>/dev/null
}
# Comparte selección Android directo a la IA:
share-ask() { termux-share -a send 2>/dev/null; echo "pega el texto y usa: ask \"...\""; }

# --- Banner Tron (desactivable) ---
if [[ -f ~/.termux/banner && -z "$TRON_QUIET" ]]; then
  cat ~/.termux/banner
fi
