PS1='[\u@\h \W]\$'

# Alias
alias ls='ls --color=auto -al'

export GPG_TTY=$(tty)
export GCM_CREDENTIAL_STORE=gpg
. "$HOME/.cargo/env"
source /usr/share/nvm/init-nvm.sh
export PATH=/home/zzzpx0/.local/bin:$PATH
eval "$(starship init bash)"
eval "$(zoxide init bash)"

# sing-box proxy toggle (bwg-la)
alias proxyon="systemctl --user start sing-box-bwg && sleep 1 && systemctl --user is-active sing-box-bwg"
alias proxyoff="systemctl --user stop sing-box-bwg"
alias proxystatus="systemctl --user status sing-box-bwg --no-pager"
