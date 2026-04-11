# bashrc settings I want to make available to my codex container so I have a
# consistent dev environment within the container

# Helpful pkill alias
alias pkill="pkill -ef"

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
shopt -s globstar

# can just type the name of a directory to go to it
shopt -s autocd

# corrects minor spelling errors
shopt -s cdspell
shopt -s dirspell

# expansion will include dot files
shopt -s dotglob

# extended glob pattern matching
shopt -s extglob

# don't expand an empty line on TAB completion
shopt -s no_empty_cmd_completion

# ignore case on matching
shopt -s nocaseglob


# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# have less interpret color by default
alias less="/usr/bin/less -R"


# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi


export PATH=".:$PATH"

# --- Improved LS Colors for Dark Background (macOS) ---

# Enable colorized output
export CLICOLOR=1

alias ls='ls --color=always -F'
export LS_COLORS="di=$(color bold cyan):ln=$(color bold magenta):so=1;35:pi=33:ex=1;92:bd=1;33;40:cd=1;33;40:su=37;41:sg=30;43:tw=30;46:ow=34;46"

## Convenient aliases
alias ll='ls --color=always -alF'
alias la='ls --color=always -AlF'
alias ltr='ls --color=always -ltr'
alias l='ls -CF'

# ps by default prints a more useful output (for me).
# prints out user, pid, tid, and command line.  processes are
# organized in trees like htop
alias ps="ps xf   -o euser,pid,tid -o %a --lines 25 --headers"


# Define some shortcuts for some colors
CLR_RESET="\[$(ansi reset)\]"
CLR_ERR="\[$(ansi red bold)\]"
CLR_WARN="\[$(ansi yellow bold)\]"
CLR_INFO="\[$(ansi green)\]"
CLR_DIM="\[$(ansi dim)\]"
CLR_TAG="\[$(ansi cyan bold)\]"
CLR_PATH="\[$(ansi blue)\]"
CLR_NUM="\[$(ansi magenta)\]"

# Add color to common keywords, numbers, etc.  Helpful most of the
# time.
colorize() {
  local rules='
    # severity tokens anywhere
    s/\b(ERROR|FATAL|CRITICAL)\b/$ENV{CLR_ERR}$1$ENV{CLR_RESET}/g;
    s/\b(WARN|WARNING)\b/$ENV{CLR_WARN}$1$ENV{CLR_RESET}/g;
    s/\b(INFO|NOTICE)\b/$ENV{CLR_INFO}$1$ENV{CLR_RESET}/g;

    # timestamps (example ISO-ish)
    s/\b(\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})?)\b/
      $ENV{CLR_DIM}$1$ENV{CLR_RESET}/gx;

    # bracketed tags like [module] [thread-1]
    s/(\[[^\]]+\])/$ENV{CLR_TAG}$1$ENV{CLR_RESET}/g;

    # paths (very rough; tweak as needed)
    s#\b(/[^ \t\n"'"'"']+)#${ENV{CLR_PATH}}$1$ENV{CLR_RESET}#g;

    # numbers (standalone or simple decimals)
    s/\b(\d+(?:\.\d+)?)\b/$ENV{CLR_NUM}$1$ENV{CLR_RESET}/g;
  '

  # Export style vars so Perl can use them safely
  env \
    CLR_RESET="$CLR_RESET" \
    CLR_ERR="$CLR_ERR" \
    CLR_WARN="$CLR_WARN" \
    CLR_INFO="$CLR_INFO" \
    CLR_DIM="$CLR_DIM" \
    CLR_TAG="$CLR_TAG" \
    CLR_PATH="$CLR_PATH" \
    CLR_NUM="$CLR_NUM" \
    perl -pe "$rules"
}

colorshell() {
  # -q: quiet, -f: flush output, /dev/null: don't save transcript
  script -q -f /dev/null | colorize
}

# right now its an alias but would be nice if I could colorize by
# default.
alias C='colorize'

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        color_prompt=yes
    else
        color_prompt=
    fi
fi

PROMPT_COLOR="\[$(ansi bold green)\]"
CONTEXT_COLOR="\[$(ansi bold dark_orange3b)\]"
PATH_COLOR="\[$(ansi cyan)\]"
YELLOW_COLOR="\[$(ansi yellow)\]"
CLR_RESET="\[$(ansi reset)\]"

# I use this to give a visual marker to my prompts when I want it.
# Sort of like setting a reminder of what the terminal is for.
CONTEXT_STRING=""

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}'"${YELLOW_COLOR}"'\u@\h '"${CONTEXT_COLOR}"'${CONTEXT_STRING}'"${CLR_RESET}"':'"${PATH_COLOR}"'\w'"${CLR_RESET}"'\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h (container):\w\$ '
fi
#unset color_prompt force_color_prompt

echo TERM: $TERM


# colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

alias bashrc="source ~/.bashrc"

