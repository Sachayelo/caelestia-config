-- ~/.config/caelestia/hosts/portable.lua
-- Réglages propres au portable ASUS TUF Dash F15 (Intel + RTX 3050)
-- Chargé par hypr-user.lua via le lien hypr-local.lua -> hosts/portable.lua

------------------------------------------------------------
-- Touches ASUS
------------------------------------------------------------
hl.bind("XF86Launch1", hl.dsp.exec_cmd("rog-control-center"))  -- bouton Armoury Crate
-- Fn+F4 (envoie XF86Launch4 sur ce modèle) : mode RGB suivant
hl.bind("XF86Launch4", hl.dsp.exec_cmd("asusctl aura effect --next-mode"))
 
-- Fn+F5 (envoie XF86Launch3 sur ce modèle) : profil de performance suivant
hl.bind("XF86Launch3", hl.dsp.exec_cmd(
    [[sh -c 'asusctl profile next && notify-send "Profil ASUS" "$(asusctl profile get)"']]))
 
-- Luminosité de l'écran
hl.bind("XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -d intel_backlight set 5%+"),
    { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -d intel_backlight set 5%-"),
    { repeating = true, locked = true })
 
-- Rétroéclairage clavier
hl.bind("XF86KbdBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -d asus::kbd_backlight set 33%+"),
    { repeating = true, locked = true })
hl.bind("XF86KbdBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -d asus::kbd_backlight set 33%-"),
    { repeating = true, locked = true })

------------------------------------------------------------
-- Boot direct sur le lock screen Caelestia
-- (SDDM fait l'autologin ; l'écran reste noir jusqu'à ce que le lock soit affiché)
------------------------------------------------------------
hl.config({ misc = { background_color = "rgb(000000)" } })  -- pas de flash gris au démarrage

hl.on("hyprland.start", function()
    pcall(function() hl.dispatch(hl.dsp.dpms({ action = "off" })) end)  -- noir immédiat
    hl.exec_cmd("$HOME/.local/bin/caelestia-boot-lock")
end)

------------------------------------------------------------
-- Petit boost de luminosité logiciel (l'écran est déjà au max matériel)
-- Réglage de l'intensité : BOOST dans shaders/boost.frag
------------------------------------------------------------
hl.config({ decoration = { screen_shader = os.getenv("HOME") .. "/.config/caelestia/shaders/boost.frag" } })
