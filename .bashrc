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

# sing-box proxy toggle (proxy)
alias proxyon="systemctl --user start sing-box-proxy && sleep 1 && systemctl --user is-active sing-box-proxy"
alias proxyoff="systemctl --user stop sing-box-proxy"
alias proxystatus="systemctl --user status sing-box-proxy --no-pager"
