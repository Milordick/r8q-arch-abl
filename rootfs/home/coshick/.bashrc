# r8q: ensure user tool dirs are in PATH for interactive bash too
[ -r /etc/profile.d/20-user-local-path.sh ] && . /etc/profile.d/20-user-local-path.sh

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
