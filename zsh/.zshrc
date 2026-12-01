((${+commands[direnv]})) && emulate zsh -c "$(direnv export zsh)"

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.config/zsh/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export LANG=en_US.UTF-8
export EDITOR=nvim

autoload -Uz compinit
compinit

eval "$(sheldon source)"

eval "$(fzf --zsh)"
export FZF_DEFAULT_OPTS='--highlight-line'

export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"
export PATH="$HOME/.rive/bin:$PATH"

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias ls='eza --icons --group-directories-first'
alias la='eza -a --icons --group-directories-first'
alias ll='eza -l --icons --group-directories-first'
alias lt='eza -aT --icons --group-directories-first'

alias cat='bat'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

eval "$(zoxide init zsh)"

alias grep='rg'

alias livesrv='npx -y live-server --host=127.0.0.1'

# mkdirしてすぐにcdする関数
mkcd() {
  mkdir -p "$1" && cd "$1"
}

# 動画をDiscordに貼れるサイズ（既定9.5MB）のmp4にする
vcompress() {
  local in="$1" mb="${2:-9.5}"
  [[ -f "$in" ]] || { echo "usage: vcompress <video> [MB=9.5]"; return 1; }
  local out="${in:r}_discord.mp4" log="${TMPDIR:-/tmp}/vcompress-$$"
  local -i limit=$(( mb * 1000000 )) abr=96 try size
  local dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$in")
  local -i vbr=$(( limit * 8 / 1000 / dur - abr ))
  for try in 1 2 3; do
    (( vbr < 150 )) && { echo "長すぎる: ${dur}s を ${mb}MB に収めると画質が崩れる"; return 1; }
    local -i side=$(( vbr < 2500 ? 1280 : 1920 ))
    local vf="scale='min($side,iw)':'min($side,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2"
    local -a v=(-vf "$vf" -c:v libx264 -preset slow -b:v ${vbr}k -maxrate $(( vbr * 3 / 2 ))k -bufsize $(( vbr * 2 ))k -pix_fmt yuv420p -passlogfile "$log")
    ffmpeg -hide_banner -loglevel error -y -i "$in" $v -pass 1 -an -f null /dev/null &&
    ffmpeg -hide_banner -loglevel error -y -i "$in" $v -pass 2 -c:a aac -b:a ${abr}k -movflags +faststart "$out" || { rm -f "$log"*; return 1; }
    size=$(wc -c < "$out")
    (( size <= limit )) && break
    vbr=$(( (vbr + abr) * limit * 0.95 / size - abr ))
  done
  rm -f "$log"*
  (( size <= limit )) || { echo "${mb}MB に収まらなかった: $out"; return 1; }
  printf "%s (%.1fMB)\n" "$out" $(( size / 1e6 ))
}

((${+commands[gshuf]})) && alias shuf='gshuf'

eval "$(mise activate zsh)"
((${+commands[direnv]})) && emulate zsh -c "$(direnv hook zsh)"

for f in ~/.config/zsh/hidden/*.zsh(N); do
  source "$f"
done

# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh.
[[ ! -f ~/.config/zsh/.p10k.zsh ]] || source ~/.config/zsh/.p10k.zsh

# pnpm
export PNPM_HOME="/Users/wisteria/Library/pnpm"
case ":$PATH:" in
*":$PNPM_HOME:"*) ;;
*) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
