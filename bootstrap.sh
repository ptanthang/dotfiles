#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() {
  case $1 in
    ERROR|error) shift; printf "\033[31m[!] ERROR:::\033[0m %b\n" "$@" ;;
    INFO|info)   shift; printf "\033[34m[+] INFO:::\033[0m %b\n" "$@" ;;
    WARN|warn)   shift; printf "\033[33m[!] WARN:::\033[0m %b\n" "$@" ;;
    *)                  printf "\033[34m[+] INFO:::\033[0m %b\n" "$@" ;;
  esac
}

is_symlink_to() {
    local path="$1"
    local target="$2"
    [ -L "$path" ] && [ "$(readlink "$path")" = "$target" ]
}

path_exists() {
    local path="$1"
    [ -e "$path" ] || [ -L "$path" ]
}

link() {
    local src="$1"
    local dest="$2"

    mkdir -p "$(dirname "$dest")"

    if is_symlink_to "$dest" "$src"; then
        log info "$dest -> $src (already linked)"
        return
    fi

    if path_exists "$dest"; then
        log warn "removing existing $dest"
        rm -rf "$dest"
    fi

    ln -s "$src" "$dest"
    log info "linked $dest -> $src"
}

CLAUDE_ITEMS=(CLAUDE.md settings.json hooks skills commands)

link "$DOTFILES_DIR/nvim"       "$HOME/.config/nvim"
link "$DOTFILES_DIR/ghostty"    "$HOME/.config/ghostty"
link "$DOTFILES_DIR/.zshrc"     "$HOME/.zshrc"
link "$DOTFILES_DIR/.tmux.conf" "$HOME/.tmux.conf"
for item in "${CLAUDE_ITEMS[@]}"; do
    link "$DOTFILES_DIR/claude/$item" "$HOME/.claude/$item"
done
