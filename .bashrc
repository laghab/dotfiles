#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
export KENARI_API_KEY="your_kenari_api_key_here"

# opt out of CLI telemetry
export DISABLE_TELEMETRY=1
export NEXT_TELEMETRY_DISABLED=1


# Added by Antigravity CLI installer
export PATH="/home/raghav/.local/bin:$PATH"
