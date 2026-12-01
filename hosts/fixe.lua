-- hosts/fixe.lua — écrans du PC fixe

-- TV 19" (HDMI) — à gauche
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",     position = "0x0",    scale = 1 })

-- AOC 27G2G8 (DisplayPort) — principal, 240 Hz
hl.monitor({ output = "DP-2",     mode = "1920x1080@239.96", position = "1920x0", scale = 1 })

-- AOC Agon Pro QD-OLED — à activer une fois branché (vérifier le nom avec hyprctl monitors)
-- hl.monitor({ output = "DP-1", mode = "highrr", position = "3840x0", scale = 1 })

-- ─── Bureaux par écran : AOC 1-10 | TV 11-20 ───
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i),      monitor = "DP-2",     default = (i == 1) })
    hl.workspace_rule({ workspace = tostring(i + 10), monitor = "HDMI-A-1", default = (i == 1) })
end

-- Super+² : aller sur l'autre écran | Super+Shift+² : y envoyer la fenêtre
local function autre_ecran(action)
    return function()
        local ws = hl.get_active_workspace()
        if not ws or type(ws.id) ~= "number" or ws.id < 1 then return end
        local cible = ws.id <= 10 and ws.id + 10 or ws.id - 10
        if action == "move" then
            hl.dispatch(hl.dsp.window.move({ workspace = cible }))
        else
            hl.dispatch(hl.dsp.focus({ workspace = cible }))
        end
    end
end

hl.bind("SUPER + twosuperior",         autre_ecran("focus"))
hl.bind("SUPER + SHIFT + twosuperior", autre_ecran("move"))

------------------------------------------------------------
-- Boot direct sur le lock screen Caelestia
-- (SDDM fait l'autologin ; l'écran reste noir jusqu'à ce que le lock soit affiché)
------------------------------------------------------------
hl.config({ misc = { background_color = "rgb(000000)" } })  -- pas de flash gris au démarrage

hl.on("hyprland.start", function()
    pcall(function() hl.dispatch(hl.dsp.dpms({ action = "off" })) end)  -- noir immédiat
    hl.exec_cmd("$HOME/.local/bin/caelestia-boot-lock")
end)
