# Thèmes

Un thème = un dossier ici (`theme.conf`, `pdp.png` facultative) + un dossier de fonds du
**même nom** dans `~/Images/Wallpapers/` (et une copie dans `fonds/` ici pour l'autre PC,
recopiée par `install.sh`). Choisir un de ces fonds dans le sélecteur applique le thème.

`theme.conf` :

| clé | valeurs |
|---|---|
| `variante` | `tonalspot` (sobre), `vibrant`, `expressive`, `fidelity` (fidèle à la couleur), `fruitsalad`, `rainbow`, `content`, `monochrome`, `neutral` |
| `mode` | `dark` ou `light` |
| `couleur` | vide = tirée du fond ; sinon `#rrggbb` = couleur de base imposée |
| `transition` | animation au changement de fond : `fondu`, `encre`, `pixels`, `lame`, `brume`, `bandes`, `fontaine`, `reload`, `bris`, `splat` ; plusieurs séparées par des virgules = une au hasard |
| `bord` | `#rrggbb` : couleur du bord de la transition (sinon `couleur`, sinon la couleur principale) |
| `police` | nom d'une police (ex. `VCR OSD Mono`) pour les horloges et le nom dans le sélecteur ; un `.ttf`/`.otf` posé dans le dossier du thème est installé tout seul |
| `cadrage` | `zone` : l'image entière tient dans la zone visible (hors barre et cadre) au lieu de remplir l'écran |
| *nom de couleur* | ex. `primary=#ff1f1f` : force cette couleur (noms : voir `~/.local/state/caelestia/scheme.json`) |
| `firefox.`*nom de couleur* | ex. `firefox.surface=#06246e` : pareil, mais seulement dans Firefox (`surface` = barre d'onglets, `surfaceContainer` = barre d'outils et menus, `surfaceContainerHighest` = barre d'adresse, `secondaryContainer` = onglet actif) |
| `hud` | `persona` : date, moment de la journée et phase de la lune sur le bureau (et teinte verte entre minuit et une heure) |
| `style` | `anguleux` : traits droits au lieu des vagues (lecteur, barres, jauges, verrouillage) et pas de chat qui danse sous le lecteur ; un `media.gif` dans le dossier du thème le remplace |

Commandes : `theme` (liste), `theme Minecraft` (bascule). Firefox suit les couleurs en direct
(`firefox/caelestia.cfg`).

Fichiers facultatifs dans le dossier d'un thème : `pdp.png|jpg` (photo de profil), `firefox.png|jpg`
(fond du nouvel onglet Firefox, sinon celui du bureau), `son.ogg|wav|mp3` (joué une fois
en passant sur le thème), `media.gif`
(sous le lecteur du dashboard), `session.gif` (le personnage qui tourne dans le menu Éteindre),
une police `.ttf`/`.otf` (installée toute seule).

Firefox suit aussi en direct (onglets, barres, menus, nouvel onglet et son fond), une fois
`sudo ~/.config/caelestia/firefox/installer.sh` lancé et Firefox redémarré. Avec `firefox=natif`
dans `theme.conf`, il garde le thème choisi dans ses réglages et seul le fond change. Un fond
intégré de Firefox choisi à la main n'est pas remplacé.
