#!/bin/sh
# À lancer avec sudo : sudo ~/.config/caelestia/securite/installer.sh
set -e
[ "$(id -u)" = 0 ] || { echo "Lance-le avec sudo."; exit 1; }
D=$(dirname "$(readlink -f "$0")")
install -Dm644 "$D/pare-feu.nft"      /etc/pare-feu/pare-feu.nft
install -Dm644 "$D/reseaux-surs"      /etc/pare-feu/reseaux-surs
install -Dm755 "$D/sync"              /usr/local/lib/pare-feu/sync
install -Dm755 "$D/nm-dispatcher"     /etc/NetworkManager/dispatcher.d/50-pare-feu
install -Dm644 "$D/pare-feu.service"  /etc/systemd/system/pare-feu.service
systemctl daemon-reload
systemctl enable --now pare-feu.service
systemctl restart pare-feu.service
echo "✓ pare-feu actif"

if [ -d /etc/my.cnf.d ]; then
    install -Dm644 "$D/mariadb-local.cnf" /etc/my.cnf.d/zz-local.cnf
    systemctl try-restart mariadb.service && echo "✓ MariaDB limitée à la machine"
fi
install -Dm644 "$D/resolved-sans-llmnr.conf" /etc/systemd/resolved.conf.d/sans-llmnr.conf
systemctl try-restart systemd-resolved.service && echo "✓ LLMNR coupé"

if systemctl is-enabled -q sshd.service 2>/dev/null && [ ! -s "$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)/.ssh/authorized_keys" ]; then
    systemctl disable --now sshd.service && echo "✓ SSH coupé (aucune clé autorisée, donc inutilisé)"
fi
if systemctl is-enabled -q docker.service 2>/dev/null; then
    systemctl disable --now docker.service containerd.service 2>/dev/null || true
    systemctl enable docker.socket && echo "✓ Docker ne démarre plus qu'à la première commande docker"
fi
echo
echo "Ports ouverts au réseau maintenant :"
nft list chain inet pare-feu input | grep -E "dport" | sed 's/^ */  /'
echo "Réseaux sûrs actifs : $(nft list set inet pare-feu surs | grep -o 'elements = {[^}]*}' || echo aucun)"
