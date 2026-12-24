# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions

# Prompt: current dir, then a dot colored by last exit status (green ok, red error)
# export PS1="%F{white}%~%f %(?.%F{white}.%F{red})●%f "

# af-magic prompt (oh-my-zsh theme via zinit)
setopt promptsubst
zstyle ':omz:alpha:lib:git' async-prompt no
zinit snippet OMZL::spectrum.zsh
zinit snippet OMZL::git.zsh
zinit snippet OMZL::prompt_info_functions.zsh
zinit snippet OMZL::theme-and-appearance.zsh
zinit snippet OMZT::af-magic

# fzf: key bindings (Ctrl-T files, Ctrl-R history, Alt-C cd) and fuzzy completion
source <(fzf --zsh)

# fzf appearance, Everforest dark palette
fzf_opts=(
  # Layout: prompt on top, rounded box, no scrollbar
  --layout=reverse
  --border=rounded
  --padding=1,2
  --margin=1
  --no-scrollbar

  # Prompt, cursor and multi-select symbols
  --prompt="'> '"
  --pointer="'>'"
  --marker="'+'"

  # Colors
  --color=bg:-1              # background (-1 = terminal default)
  --color=fg:#d3c6aa         # item text
  --color=bg+:#3d484d        # current line background
  --color=fg+:#d3c6aa:bold   # current line text
  --color=hl:#e67e80         # matched chars
  --color=hl+:#e67e80:bold   # matched chars on current line
  --color=query:#d3c6aa:bold # query text
  --color=prompt:#d699b6     # prompt
  --color=pointer:#e69875    # pointer on current line
  --color=marker:#a7c080     # multi-select marker
  --color=info:#83c092       # match count line
  --color=spinner:#d699b6    # loading spinner
  --color=header:#7fbbb3     # header
  --color=border:#859289     # box border
  --color=gutter:#232a2e     # left edge bar
)
export FZF_DEFAULT_OPTS="${fzf_opts[*]}"
unset fzf_opts

# Per-widget overrides: history search layout, tmux popup
export FZF_CTRL_R_OPTS="--reverse"
export FZF_TMUX_OPTS="-p 60%,60%"  # popup width,height

function thanos(){
    kill -9 $(lsof -t -i:$1)
}

# v: open given files in nvim, or pick one with fzf if none given
function open_nvim() {
    if [[ $# -gt 0 ]]; then
        nvim "$@"
    else
        nvim $(fzf --tmux 60%,60%)
    fi
}

function git_push() {
  local current_branch
  current_branch=$(git rev-parse --abbrev-ref HEAD)

  git push origin -u $current_branch
}

alias gp=git_push
alias gs="git status"
alias gl='git log --graph --name-status --pretty=format:"%C(red)%h %C(reset)(%cd) %C(green)%an %Creset%s %C(yellow)%d%Creset" --date=relative'
alias v=open_nvim
alias ls="ls --color"
alias g="git"
alias tf="terraform"

# History file for zsh
HISTFILE=~/.zsh_history

# How many commands to store in history
HISTSIZE=10000
SAVEHIST=10000

# Share history in every terminal session
setopt SHARE_HISTORY

# Activate tools installed by mise
eval "$(mise activate zsh)"
eval "$(zoxide init zsh)"
