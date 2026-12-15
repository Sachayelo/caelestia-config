#!/bin/sh
# À lancer avec sudo : sudo ~/.config/caelestia/firefox/installer.sh
set -e
[ "$(id -u)" = 0 ] || { echo "Lance-le avec sudo."; exit 1; }
D=$(dirname "$(readlink -f "$0")")
install -Dm644 "$D/caelestia-pref.js" /usr/lib/firefox/defaults/pref/caelestia.js
install -Dm644 "$D/caelestia.cfg"     /usr/lib/firefox/caelestia.cfg
echo "✓ installé : redémarre Firefox une fois"
