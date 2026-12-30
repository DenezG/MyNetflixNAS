#!/bin/sh
# Lancé par gluetun (VPN_PORT_FORWARDING_UP_COMMAND) à chaque fois que ProtonVPN ouvre des ports.
# $1 = ports ouverts, séparés par une virgule, ex. "41234,52345"
#   1er port -> qBittorrent (via son API, comme avant)
#   2e port  -> slskd (écrit dans slskd.yml, que slskd recharge tout seul)
PORTS="$1"
P1="${PORTS%%,*}"
P2="${PORTS#*,}"
[ "$P2" = "$PORTS" ] && P2=""
echo "[port-forward] ports VPN: qbittorrent=$P1 slskd=${P2:-aucun}"

wget -qO- --retry-connrefused --post-data "json={\"listen_port\":$P1}" \
  http://127.0.0.1:8080/api/v2/app/setPreferences 2>&1

Y=/slskd/slskd.yml
if [ -n "$P2" ] && [ -f "$Y" ]; then
  # Réécrit le fichier sur place (cat >) pour garder son propriétaire, lisible par slskd
  sed -E "s/^(  listen_port: )[0-9]+/\1$P2/" "$Y" > /tmp/slskd.yml.new && cat /tmp/slskd.yml.new > "$Y"
  echo "[port-forward] slskd.yml: listen_port=$P2"
fi
