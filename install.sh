#!/usr/bin/env bash
# Installe ma config Caelestia sur une machine.
# Usage : ./install.sh <machine>      (ex. ./install.sh fixe)
#   <machine> = nom d'un fichier de hosts/ (portable, fixe…)
#
# Idempotent : on peut le relancer sans risque. Rien n'est supprimé :
# un fichier existant n'est remplacé qu'après confirmation, et il est
# d'abord renommé en <fichier>.bak-AAAA-MM-JJ.

set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ATTENDU="$HOME/.config/caelestia"
DATE="$(date +%F)"

info()   { printf '\e[1;34m::\e[0m %s\n' "$*"; }
ok()     { printf '   \e[32m✓\e[0m %s\n' "$*"; }
saute()  { printf '   \e[33m–\e[0m %s\n' "$*"; }
erreur() { printf '\e[1;31mErreur :\e[0m %s\n' "$*" >&2; exit 1; }

# Demande confirmation (réponse par défaut : non)
confirmer() {
    local rep
    [[ -t 0 ]] || erreur "confirmation nécessaire ($1) mais pas de terminal interactif."
    read -rp "   $1 [o/N] " rep
    [[ "$rep" =~ ^[oOyY]$ ]]
}

# lier <cible> <lien> : crée le lien symbolique <lien> -> <cible>
lier() {
    local cible="$1" lien="$2"
    if [[ -L "$lien" && "$(readlink "$lien")" == "$cible" ]]; then
        ok "$lien (déjà en place)"
        return
    fi
    if [[ -e "$lien" || -L "$lien" ]]; then
        if confirmer "$lien existe déjà. Le remplacer (l'ancien sera renommé en .bak-$DATE) ?"; then
            mv -- "$lien" "$lien.bak-$DATE"
        else
            saute "$lien conservé tel quel"
            return
        fi
    fi
    mkdir -p -- "$(dirname "$lien")"
    ln -s -- "$cible" "$lien"
    ok "$lien -> $cible"
}

# --- Vérifications -------------------------------------------------------
[[ $# -eq 1 ]] || { echo "Usage : $0 <machine>"; echo "Machines : $(cd "$REPO/hosts" && ls *.lua | sed 's/\.lua$//' | xargs)"; exit 1; }
MACHINE="$1"
[[ -f "$REPO/hosts/$MACHINE.lua" ]] || erreur "hosts/$MACHINE.lua n'existe pas."
[[ "$REPO" == "$ATTENDU" ]] || erreur "le dépôt doit être cloné dans $ATTENDU (il est dans $REPO)."

# --- 1. Réglages propres à la machine ------------------------------------
info "Machine : $MACHINE"
lier "hosts/$MACHINE.lua" "$REPO/hypr-local.lua"

# --- 2. Fichiers hors du dossier -----------------------------------------
info "Liens kitty et scripts"
lier "$REPO/kitty/kitty.conf"         "$HOME/.config/kitty/kitty.conf"
lier "$REPO/bin/capture-ecran"        "$HOME/.local/bin/capture-ecran"
lier "$REPO/bin/caelestia-boot-lock"  "$HOME/.local/bin/caelestia-boot-lock"

lier "$REPO/bin/caelestia-shell-patch" "$HOME/.local/bin/caelestia-shell-patch"
lier "$REPO/bin/localsend-widget"      "$HOME/.local/bin/localsend-widget"
lier "$REPO/bin/myges"                 "$HOME/.local/bin/myges"
lier "$REPO/bin/theme"                 "$HOME/.local/bin/theme"

# --- 2b. Patches du shell (shell-patches/) -------------------------------
# Le hook pacman réapplique les patches à chaque mise à jour de caelestia-shell.
info "Patches du shell Caelestia"
HOOK=/etc/pacman.d/hooks/caelestia-shell-patches.hook
HOOK_CONTENU="$(sed -e "s|UTILISATEUR|$USER|g" -e "s|DOSSIER_PERSO|$HOME|g" "$REPO/pacman/caelestia-shell-patches.hook")"
if [[ -f "$HOOK" && "$(cat "$HOOK")" == "$HOOK_CONTENU" ]]; then
    ok "$HOOK (déjà en place)"
elif confirmer "Installer le hook pacman $HOOK (demande sudo) ?"; then
    sudo install -Dm644 /dev/stdin "$HOOK" <<< "$HOOK_CONTENU"
    ok "$HOOK installé"
else
    saute "hook pacman non installé"
fi
if "$REPO/bin/caelestia-shell-patch"; then
    ok "shell reconstruit avec les patches"
else
    saute "patches non appliqués (voir ci-dessus)"
fi

# --- 2c. Pare-feu et services réseau (securite/) -------------------------
info "Pare-feu"
if systemctl is-active -q pare-feu.service && cmp -s "$REPO/securite/pare-feu.nft" /etc/pare-feu/pare-feu.nft \
        && cmp -s "$REPO/securite/reseaux-surs" /etc/pare-feu/reseaux-surs; then
    ok "pare-feu (déjà en place)"
elif confirmer "Installer le pare-feu et fermer les services réseau inutiles (demande sudo) ?"; then
    sudo "$REPO/securite/installer.sh" && ok "pare-feu installé"
else
    saute "pare-feu non installé"
fi

# --- 3. Fonds d'écran ----------------------------------------------------
IMAGES="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Images")"
WALLS="$IMAGES/Wallpapers"
info "Fonds d'écran -> $WALLS"
mkdir -p -- "$WALLS"
# --update=none : ne remplace jamais un fichier déjà présent
cp -p --update=none -- "$REPO"/look/wallpapers/* "$WALLS"/
ok "$(ls "$REPO/look/wallpapers" | wc -l) images (les fichiers existants n'ont pas été touchés)"
# Fonds des thèmes : un sous-dossier par thème (catégorie du sélecteur)
for d in "$REPO"/themes/*/fonds; do
    [[ -d "$d" ]] || continue
    nom="$(basename "$(dirname "$d")")"
    mkdir -p "$WALLS/$nom"
    cp -p --update=none -- "$d"/* "$WALLS/$nom"/ 2>/dev/null || true
done
ok "fonds des thèmes copiés"

# Firefox suit le thème en direct (couleurs, barres, fond du nouvel onglet)
if [[ -d /usr/lib/firefox ]]; then
    if cmp -s "$REPO/firefox/caelestia.cfg" /usr/lib/firefox/caelestia.cfg &&
        cmp -s "$REPO/firefox/caelestia-pref.js" /usr/lib/firefox/defaults/pref/caelestia.js; then
        ok "Firefox : déjà branché sur les thèmes"
    elif confirmer "Brancher Firefox sur les thèmes (demande sudo) ?"; then
        sudo "$REPO/firefox/installer.sh"
    fi
fi

# --- 4. Fond d'écran et thème --------------------------------------------
info "Fond d'écran et thème"
WALL="$WALLS/$(basename "$(cat "$REPO/look/wallpaper-path.txt")")"
# shellcheck source=look/theme.conf
source "$REPO/look/theme.conf"   # name, flavour, mode, variant

if ! command -v caelestia >/dev/null; then
    saute "commande caelestia introuvable : thème non appliqué"
elif [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    saute "pas dans une session Hyprland : relance le script depuis Hyprland pour appliquer le thème"
elif confirmer "Appliquer le fond d'écran $(basename "$WALL") et le thème $name/$flavour ($mode, $variant) ?"; then
    caelestia wallpaper -f "$WALL"
    caelestia scheme set -n "$name" -f "$flavour" -m "$mode" -v "$variant"
    ok "fond d'écran et thème appliqués"
else
    saute "thème conservé"
fi

# --- 5. Rechargement -----------------------------------------------------
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    info "Rechargement de Hyprland"
    hyprctl reload >/dev/null
    erreurs="$(hyprctl configerrors)"
    if [[ -n "${erreurs//[[:space:]]/}" ]]; then
        printf '%s\n' "$erreurs"
        erreur "Hyprland signale des erreurs de config (voir ci-dessus)."
    fi
    ok "aucune erreur de config"
fi

info "Terminé."
