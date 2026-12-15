# caelestia-config

Ma config [Caelestia](https://github.com/caelestia-dots) (Hyprland en Lua) : raccourcis, thème, fonds d'écran, kitty et mes scripts.
Le dossier de travail est `~/.config/caelestia/`.

| Fichier / dossier | Rôle |
|---|---|
| `hypr-user.lua`, `hypr-vars.lua` | réglages Hyprland communs à toutes les machines |
| `hosts/<machine>.lua` | réglages propres à une machine (écrans, touches ASUS…) |
| `hypr-local.lua` | lien vers `hosts/<machine>.lua`, **non versionné** |
| `shell.json`, `cli.json`, `monitors/` | réglages du shell et de la CLI Caelestia |
| `kitty/kitty.conf` | lié depuis `~/.config/kitty/kitty.conf` |
| `bin/` | scripts, liés depuis `~/.local/bin/` |
| `look/` | thème, fond d'écran actuel et collection de fonds d'écran |

## Installer sur une nouvelle machine

Prérequis : Arch + Hyprland + `caelestia-shell` / `caelestia-cli` déjà installés, et `gh` connecté (`gh auth login`).

```sh
# 1. Mettre de côté le dossier créé par Caelestia (s'il existe)
mv ~/.config/caelestia ~/.config/caelestia.orig

# 2. Cloner le dépôt à sa place
gh repo clone Sachayelo/caelestia-config ~/.config/caelestia

# 3. Installer, depuis une session Hyprland, en donnant le nom de la machine
~/.config/caelestia/install.sh fixe      # ou : portable
```

Le script crée les liens, copie les fonds d'écran dans `~/Images/Wallpapers`, applique le fond d'écran et le thème, puis recharge Hyprland.
Il demande toujours avant de remplacer un fichier (l'ancien est renommé en `.bak-AAAA-MM-JJ`) et peut être relancé sans risque.

Sur le fixe, compléter ensuite les noms des écrans dans `hosts/fixe.lua` (`hyprctl monitors all`), puis `hyprctl reload`.

**Nouvelle machine ?** Copier `hosts/fixe.lua` en `hosts/<nom>.lua`, l'adapter, puis `./install.sh <nom>`.

## Synchroniser

```sh
cd ~/.config/caelestia

# Récupérer les changements faits sur l'autre PC
git pull

# Envoyer mes changements
git add -A
git commit -m "ce que j'ai changé"
git push
```

Après un `git pull` : `hyprctl reload` (Hyprland) ; kitty prend les changements à la prochaine fenêtre.

Pour mettre à jour le thème enregistré après l'avoir changé :

```sh
cd ~/.config/caelestia/look
for o in n f m v; do caelestia scheme get -$o; done   # puis reporter dans theme.conf
cp ~/.local/state/caelestia/wallpaper/path.txt wallpaper-path.txt
```

## Modifs du shell (`shell-patches/`)

Mes modifs du shell Caelestia (photo de profil ronde, bouton de volume par app dans l'OSD…)
sont stockées sous forme de patches. `bin/caelestia-shell-patch` recopie le shell du paquet
(`/etc/xdg/quickshell/caelestia`) dans `~/.config/quickshell/caelestia` et applique les patches.
Un hook pacman (`pacman/caelestia-shell-patches.hook`, installé par `install.sh`) le relance
automatiquement après chaque mise à jour de `caelestia-shell`. Si un patch ne passe plus, la
copie actuelle est conservée et pacman affiche l'erreur.

Ajouter une modif : modifier le fichier dans `~/.config/quickshell/caelestia`, puis
`diff -u /etc/xdg/quickshell/caelestia/<fichier> ~/.config/quickshell/caelestia/<fichier>`
(en-têtes `a/<fichier>` / `b/<fichier>`) dans un nouveau `shell-patches/NN-nom.patch`.

## Onglet « Cours » (MyGES)

Patch `08-dashboard-cours-myges.patch` + `bin/myges`. Super+O ouvre le dashboard sur l'onglet.
Vues Jour / Semaine / Mois / Notes, prochain cours, examens à venir, filtre, fiche détaillée.
Première ouverture : formulaire de connexion ; le mot de passe va dans le trousseau
(`secret-tool`, service `myges`), l'identifiant dans `~/.config/myges.json`, le cache dans
`~/.cache/myges/` (15 min). API non officielle de l'appli mobile (`api.kordis.fr`).
Le shell garde l'emploi du temps en mémoire (`services/MyGES.qml`) : l'onglet s'affiche tout
de suite, et une notification rappelle chaque cours 10 min avant. Le script n'est lancé qu'à
l'ouverture de l'onglet et une fois par heure ; en arrière-plan (`--background`), il n'ouvre
jamais de fenêtre de déverrouillage du trousseau.

## Dashboard fluide (patch 09)

`09-dashboard-fluide.patch` réécrit le défilement entre onglets du dashboard : un onglet n'est
construit que quand on va dessus (avant, aller du 1er au 7e construisait les 5 d'entre-deux
pendant l'animation, et l'ouverture construisait les 7). Un onglet quitté reste prêt 30 s puis
est libéré (ses minuteurs et services s'arrêtent). Partage et Météo se construisent en
arrière-plan pendant l'animation ; les autres directement (Qt 6.12 casse certains `Row`/`Loader`
construits en arrière-plan : vérifié élément par élément). Les onglets Claude et Cours lisent leurs
données dans des services (`ClaudeStats`, `MyGES`) qui les gardent entre deux ouvertures.

## Partage (LocalSend) : sécurité

`bin/localsend-widget` écoute sur le réseau local (port 53317). Protections : poignée de main TLS
hors de la boucle d'acceptation (un client muet ne bloque plus rien), 32 connexions max, corps
JSON limités, fichier coupé et supprimé s'il dépasse la taille annoncée, jeton à usage unique,
jamais d'écrasement d'un fichier existant, place disque vérifiée, une minute de blocage après
un refus, messages limités, texte des notifications échappé (le shell les affiche en Markdown),
empreinte du destinataire vérifiée à l'envoi (un appareil qui usurpe un nom est bloqué), clé
privée passée à OpenSSL en mémoire (`memfd`), jamais écrite sur disque.
L'acceptation automatique des appareils de confiance ne marche que sur un réseau sûr (voir
Pare-feu) : ailleurs, sa vérification d'identité pourrait être relayée, donc tout est demandé.

## Thèmes (`themes/`, `bin/theme`)

Un thème = un sous-dossier de `~/Images/Wallpapers/` + `themes/<Nom>/theme.conf` (+ `pdp.*`).
Choisir un de ses fonds (sélecteur, `caelestia wallpaper -f`, ou `theme <Nom>`) applique
couleurs, photo de profil et Firefox (au prochain démarrage) via `wallpaper.postHook` de
`cli.json`. Détails : `themes/README.md`.
Sélecteur plein écran : **Super+W** (patch shell 10, IPC `themes toggle`) : ← → thème,
↑ ↓ fond du thème, Entrée applique, Échap ferme. Chargé seulement à l'ouverture.

## Pare-feu (`securite/`)

`sudo securite/installer.sh` (aussi proposé par `install.sh`) installe un pare-feu nftables
(table `inet pare-feu`, service `pare-feu.service`) : tout ce qui arrive de l'extérieur est
bloqué, sauf LocalSend (partout, avec demande hors réseau sûr) et, sur un réseau sûr
seulement, Sunshine, Steam (Remote Play / transferts), Spotify Connect et mDNS.
Les réseaux sûrs sont listés dans `securite/reseaux-surs` (nom du Wi-Fi, un par ligne) ;
après modification, relancer l'installeur. Un script NetworkManager (`sync`) met à jour la
liste des interfaces sûres à chaque changement de réseau.
L'installeur limite aussi MariaDB à la machine, coupe LLMNR, coupe SSH s'il n'a aucune clé
autorisée et fait démarrer Docker seulement à la première commande `docker`.

```sh
sudo nft list table inet pare-feu      # voir les règles et les interfaces sûres
sudo systemctl stop pare-feu           # couper le pare-feu le temps d'un test
```
