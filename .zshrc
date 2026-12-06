# Zsh configuration
#
# Copyright(C) OctHe
#
# If the OS distribution only has bash, install zsh with packet manager
#
# Change the default user with
#   chsh -s /bin/zsh <USER_NAME>
#
# Test of the startup time. The time can be 0.01s with no plugins
#   time zsh -i -c exit

# Options. Get help by running
#   run-help zshoptions
setopt nobeep
setopt extended_history         # Record timestamp of command
setopt hist_ignore_dups         # Ignore duplicated commands history list
setopt hist_ignore_space        # Ignore commands that start with space
setopt hist_verify              # Show command with history expansion to user before running it
setopt complete_in_word         # Allow completion from within a word/phrase
setopt prompt_subst             # Make PROMPT works right

# Alias
alias ice='/usr/bin/git --git-dir=$HOME/.ice/ --work-tree=$HOME'

# ls
alias l='ls --color=always -lh'
alias ls='ls --color=always'
alias ll='ls --color=always -alh'

# Git
alias gst='git status'
alias ga='git add'
alias gc='git commit'
alias gco='git checkout'
alias gd='git diff'
alias gp='git push'
alias gpl='git pull'

# Grep
alias rgrep='grep --color=always --exclude-dir=.git -arn'

if command -v nvim > /dev/null 2>&1; then
    alias nvimini='NVIM_APPNAME=nvimini nvim'
fi

# Autoload functions
autoload -U compinit && compinit	# Completion initalization
autoload -U colors && colors 		# Functions to easily use colors

# ls color
eval `dircolors`

# zsh completion
# Run 'run-help zshmodules' to get help for zstyle
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'   # Complete partial words
zstyle ':completion:*' completer _complete _ignored _files # Complete with directory and file
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"         # Colored completion (different colors for dirs/files/etc)

# History file
HISTFILE=~/.zhistory
HISTSIZE=20000
SAVEHIST=20000

# Colored man when the PAGER=less
# Redefine the man command so the follow environment variables changes only for man page
function man() {

    # mb: start blinking
    # md: Start bold mode
    # me: End mb, md
    # so: Start standout mode
    # se: End so
    # us: Start underlining
    # ue: End us
    local environment=(
        LESS_TERMCAP_mb=${fg_bold[blue]} \
        LESS_TERMCAP_md=${fg_bold[blue]} \
        LESS_TERMCAP_me=${reset_color} \
        LESS_TERMCAP_so=${fg_bold[white]}${bg[green]}   \
        LESS_TERMCAP_se=${reset_color} \
        LESS_TERMCAP_us=${fg_bold[yellow]} \
        LESS_TERMCAP_ue=${reset_color}
    )

    # Set groffy's legacy output format
    # Use `man groffy` to see detail
    environment+=( GROFF_NO_SGR=1 )

    env $environment $0 $@
}

if [ -d "$HOME/.local/bin" ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# zinit: A fast zsh plugin manager
ZINIT_HOME="${HOME}/.local/share/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Autocompletion for zinit
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Plugins that are managed by zinit
# Highlight commands
zinit light zdharma-continuum/fast-syntax-highlighting

# Autosuggestion for commands
zinit light zsh-users/zsh-autosuggestions

# Remind the alias after using a command
zinit light MichaelAquilina/zsh-you-should-use

# New cd command for zsh
zinit light agkozak/zsh-z

# List directory with git features
zinit light supercrabtree/k

# TTY uses basic theme
if [[ $(tty) =~ /dev/tty[0-9]+ ]]; then

    # Use vcs_info
    autoload -Uz vcs_info

    zstyle ':vcs_info:*' enable git
    zstyle ':vcs_info:*' check-for-changes true
    zstyle ':vcs_info:*' formats '%F{blue}[%F{green}%b%F{yellow}%u%F{red}%c%F{blue}]%f'
    zstyle ':vcs_info:*' actionformats '%F{red}[%F{green}%b%F{red}|%F{magenta}%a%F{yellow}%u%F{red}%c%F{red}]%f'
    zstyle ':vcs_info:*' unstagedstr '*'
    zstyle ':vcs_info:*' stagedstr '+'
    setopt prompt_subst

    function enhanced_git_status() {
        local git_info="${vcs_info_msg_0_}"
        
        if [[ -z "$git_info" ]]; then
            return
        fi
        
        # Remote status
        if git rev-parse --git-dir > /dev/null 2>&1; then
            local upstream=$(git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null)
            
            if [[ -n "$upstream" ]]; then
                local remote_stats=($(git rev-list --left-right --count HEAD...$upstream 2>/dev/null))
                local ahead=${remote_stats[1]}
                local behind=${remote_stats[2]}
                
                if [[ $ahead -gt 0 && $behind -gt 0 ]]; then
                    git_info="$git_info %F{cyan}↕%f"
                elif [[ $ahead -gt 0 ]]; then
                    git_info="$git_info %F{green}↑$ahead%f"
                elif [[ $behind -gt 0 ]]; then
                    git_info="$git_info %F{red}↓$behind%f"
                else
                    git_info="$git_info %F{green}✓%f"
                fi
            else
                git_info="$git_info %F{red}✗%f"
            fi
        fi
        
        echo "$git_info"
    }

    PROMPT='%B%F{green}%n%f%b%F{white}:%F{yellow}%~%f$(enhanced_git_status)%F{white} %#%f '
    RPROMPT='%F{yellow}%*%f'

elif [[ $(tty) =~ /dev/pts/[0-9]+ ]]; then
    # agnoster prompt requires powerline-fonts
    #   sudo apt install fonts-powerline
    zinit light agnoster/agnoster-zsh-theme

    # Remove segment 2 of agnoster prompt. Default segments are :
    #     1	prompt_status
    #     2	prompt_context
    #     3	prompt_virtualenv
    #     4	prompt_dir
    #     5	prompt_git
    #     6	prompt_end
    AGNOSTER_PROMPT_SEGMENTS[2]=
fi

