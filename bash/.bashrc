# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# Add a directory to PATH once, however many times this file is sourced
# (nested shells, tmux panes). Usage: path_add DIR [append]
path_add() {
    [ -d "$1" ] || return
    case ":$PATH:" in
        *":$1:"*) ;;
        *) if [ "$2" = append ]; then PATH="$PATH:$1"; else PATH="$1:$PATH"; fi ;;
    esac
}

# User specific environment
path_add "$HOME/bin"
path_add "$HOME/.local/bin" # uv tools
path_add "$HOME/.opencode/bin"
# Mason's tools go last, so a uv-installed tool (e.g. ruff) wins over Mason's copy in the shell
path_add "$HOME/.local/share/nvim/mason/bin" append
export PATH

export EDITOR=nvim
export VISUAL=nvim

# History: shared across tmux panes instead of each shell overwriting the file
shopt -s histappend
HISTCONTROL=ignoreboth
HISTSIZE=50000
HISTFILESIZE=100000

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

ai-free() {
    curl -s -X POST http://127.0.0.1:9292/api/models/unload > /dev/null
    ollama ps | awk 'NR>1 {print $1}' | xargs -r -n1 ollama stop
    nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader
}

if command -v starship > /dev/null; then
    eval "$(starship init bash)"
fi
