# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

export BASE=~/linux_setup

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

source $BASE/bash/bashrc

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# See ~/.bash/ directory.  This file gets included by ~/.bash/.bashrc and 
# ~/.bash/container_bashrc.  That's a little confusing right now I think.


