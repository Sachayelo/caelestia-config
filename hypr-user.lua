-- ~/.config/caelestia/hypr-user.lua
-- Clavier + raccourcis récupérés de l'ancien rice JaKooLit
 
------------------------------------------------------------
-- Clavier français
------------------------------------------------------------
hl.config({
    input = {
        kb_layout = "fr",
    },
})
 
------------------------------------------------------------
-- Tiling classique (comme sur JaKooLit) : l'écran se partage
-- en deux à chaque nouvelle fenêtre
------------------------------------------------------------
hl.config({
    general = {
        layout = "dwindle",
    },
})

-- Ignore les applis qui demandent à s'ouvrir maximisées
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })
 
------------------------------------------------------------
-- Workspaces en AZERTY : Super + & é " ' ( - è _ ç à
--   Super + touche          -> aller au workspace
--   Super + Shift + touche  -> déplacer la fenêtre et suivre
--   Super + Ctrl + touche   -> déplacer la fenêtre sans suivre
------------------------------------------------------------
local touches = { "ampersand", "eacute", "quotedbl", "apostrophe", "parenleft",
                  "minus", "egrave", "underscore", "ccedilla", "agrave" }
 
local fn = require("utils.functions")
for i, touche in ipairs(touches) do
    hl.bind("SUPER + " .. touche,         fn.wsaction("focus", "", i))
    hl.bind("SUPER + SHIFT + " .. touche, fn.wsaction("move", "", i))
    hl.bind("SUPER + CTRL + " .. touche,  fn.wsaction("move_silent", "", i))
end
 
-- Workspace suivant / précédent
hl.bind("SUPER + period", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + comma",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + Tab",         hl.dsp.focus({ workspace = "m+1" }))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
 
------------------------------------------------------------
-- Applis
------------------------------------------------------------
hl.bind("SUPER + C", hl.dsp.exec_cmd("kitty -e claude"))      -- Claude Code
hl.bind("SUPER + B", hl.dsp.exec_cmd('xdg-open "https://"'))  -- navigateur par défaut
 
------------------------------------------------------------
-- Fenêtres
------------------------------------------------------------
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.kill())  -- tuer le processus de la fenêtre
 
------------------------------------------------------------
-- Captures d'écran : copiées dans le presse-papier (Ctrl+V direct)
-- + une copie enregistrée dans ~/Images/Screenshots
------------------------------------------------------------
-- (utilise le script ~/.local/bin/capture-ecran)
local ecran = hl.dsp.exec_cmd("$HOME/.local/bin/capture-ecran")
local zone  = hl.dsp.exec_cmd("$HOME/.local/bin/capture-ecran zone")
 
-- Écran entier
hl.bind("Print",         ecran)
hl.bind("SUPER + Print", ecran)
hl.bind("SUPER + F6",    ecran)
 
-- Zone à sélectionner à la souris
hl.bind("SUPER + SHIFT + S",     zone)
hl.bind("SUPER + SHIFT + Print", zone)
hl.bind("SUPER + SHIFT + F6",    zone)
 
------------------------------------------------------------
-- Swipe de bureau plus réactif (moins de distance à parcourir)
------------------------------------------------------------
hl.config({
    gestures = {
        workspace_swipe_distance = 400,
    },
})

------------------------------------------------------------
-- Discord au démarrage, rangé en silence dans l'espace
-- "communication" (Super+D pour l'afficher)
------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("discord", { workspace = "special:communication silent" })
end)

------------------------------------------------------------
-- LocalSend (« AirDrop » avec le téléphone), intégré au shell
--   Super+A : ouvre le dashboard sur l'onglet « Partage »
--   Envoi + réception par bin/localsend-widget, lancé par le shell
--   (patch shell 03). Ne PAS lancer l'appli LocalSend en même temps :
--   elle prendrait le même port (53317).
------------------------------------------------------------
hl.bind("SUPER + A", hl.dsp.exec_cmd("qs -c caelestia ipc call localsend open"))

-- Onglet « Claude » du dashboard (utilisation, modèle, dernières convs ; patch shell 05)
hl.bind("SUPER + I", hl.dsp.exec_cmd("qs -c caelestia ipc call claude open"))

-- Onglet « Cours » du dashboard : emploi du temps MyGES (bin/myges ; patch shell 08)
hl.bind("SUPER + O", hl.dsp.exec_cmd("qs -c caelestia ipc call myges open"))

-- Sélecteur de thèmes plein écran (bin/theme ; patch shell 10)
hl.bind("SUPER + W", hl.dsp.exec_cmd("qs -c caelestia ipc call themes toggle"))

------------------------------------------------------------
-- Lunar Client (MC) : plein écran géré par Hyprland, pas par le jeu.
-- Le plein écran interne de MC 1.8.9 (LWJGL2/X11) capture la souris
-- et bloque les clics dans Steam et les autres applis XWayland.
-- => laisser "fullscreen:false" dans MC et ne pas utiliser F11 en jeu.
------------------------------------------------------------
hl.window_rule({ match = { class = "^Lunar Client.*" }, fullscreen = true })

------------------------------------------------------------
-- Réglages propres à cette machine (lien vers hosts/<machine>.lua, non versionné)
------------------------------------------------------------
pcall(require, "hypr-local")

------------------------------------------------------------
-- Bureau suivant/précédent sans changer d'écran
-- (Super+molette, Ctrl+Super+flèches, Super+Page↑/↓)
------------------------------------------------------------
local function cycle_ws(delta, action)
    return function()
        local ws = hl.get_active_workspace()
        if not ws or type(ws.id) ~= "number" or ws.id < 1 then return end
        local base  = math.floor((ws.id - 1) / 10) * 10
        local cible = base + ((ws.id - 1 - base + delta) % 10) + 1
        if action == "move" then
            hl.dispatch(hl.dsp.window.move({ workspace = cible }))
        else
            hl.dispatch(hl.dsp.focus({ workspace = cible }))
        end
    end
end
for _, k in ipairs({ "SUPER + mouse_down", "CTRL + SUPER + Right", "SUPER + Page_Down" }) do hl.bind(k, cycle_ws(1)) end
for _, k in ipairs({ "SUPER + mouse_up", "CTRL + SUPER + Left", "SUPER + Page_Up" }) do hl.bind(k, cycle_ws(-1)) end
for _, k in ipairs({ "SUPER + ALT + mouse_down", "SUPER + ALT + Page_Down", "CTRL + SUPER + SHIFT + Right" }) do hl.bind(k, cycle_ws(1, "move")) end
for _, k in ipairs({ "SUPER + ALT + mouse_up", "SUPER + ALT + Page_Up", "CTRL + SUPER + SHIFT + Left" }) do hl.bind(k, cycle_ws(-1, "move")) end
