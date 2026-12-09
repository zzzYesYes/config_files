#!/usr/bin/env bash
# One-time setup for the sing-box bwg-la client on a new machine.
# The real bwg-la.json is NOT in git (contains proxy credentials) —
# copy it over separately, e.g.:
#   scp source-host:~/.config/sing-box/bwg-la.json ~/.config/sing-box/
set -euo pipefail

if ! command -v sing-box >/dev/null; then
  echo "install sing-box first (pacman -S sing-box)" >&2
  exit 1
fi

mkdir -p ~/.config/sing-box

if [ ! -f ~/.config/sing-box/bwg-la.json ]; then
  echo "missing ~/.config/sing-box/bwg-la.json — copy it from another machine (see header comment)" >&2
  exit 1
fi

# TUN mode needs these capabilities (one-time, per binary update)
sudo setcap 'cap_net_admin,cap_net_bind_service,cap_net_raw=ep' "$(command -v sing-box)"

mkdir -p ~/.config/systemd/user
cp "$(dirname "$0")/sing-box-bwg.service" ~/.config/systemd/user/

# CN routing rule-sets (downloaded via the tunnel if it's up, else direct)
RULE_DIR=~/.local/share/sing-box
mkdir -p "$RULE_DIR"
PROXY=""
curl -s --max-time 2 -x http://127.0.0.1:2080 https://api.ipify.org >/dev/null && PROXY="-x http://127.0.0.1:2080"
curl -fL $PROXY -o "$RULE_DIR/geosite-geolocation-cn.srs" \
  https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-geolocation-cn.srs
curl -fL $PROXY -o "$RULE_DIR/geoip-cn.srs" \
  https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-cn.srs
# config expects rule-sets here; symlink so the user unit needs no root
sudo mkdir -p /var/lib/sing-box
sudo ln -sf "$RULE_DIR/geosite-geolocation-cn.srs" "$RULE_DIR/geoip-cn.srs" /var/lib/sing-box/

systemctl --user daemon-reload

echo "done. toggle with: systemctl --user start/stop sing-box-bwg (aliases: proxyon/proxyoff)"
