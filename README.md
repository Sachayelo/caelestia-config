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
