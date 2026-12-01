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
 
for i, touche in ipairs(touches) do
    local ws = tostring(i)
    hl.bind("SUPER + " .. touche, hl.dsp.focus({ workspace = ws }))
    hl.bind("SUPER + SHIFT + " .. touche, hl.dsp.window.move({ workspace = ws }))
    hl.bind("SUPER + CTRL + " .. touche, hl.dsp.window.move({ workspace = ws, follow = false }))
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
-- Réglages propres à cette machine (lien vers hosts/<machine>.lua, non versionné)
------------------------------------------------------------
pcall(require, "hypr-local")
