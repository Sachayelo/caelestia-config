-- hosts/fixe.lua — écrans du PC fixe
-- Positions en pixels : x = 0 à gauche, la largeur d'un écran 1080p vaut 1920

-- TV 19" (HDMI) — à gauche
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1,
})

-- AOC 27G2G8 (DisplayPort) — écran principal, à droite de la TV, 240 Hz
hl.monitor({
    output   = "DP-2",
    mode     = "1920x1080@239.96",
    position = "1920x0",
    scale    = 1,
})

-- AOC Agon Pro QD-OLED — à activer une fois branché
-- (vérifie son nom avec `hyprctl monitors`, ex. DP-1, puis ajuste la position)
-- hl.monitor({
--     output   = "DP-1",
--     mode     = "highrr",
--     position = "3840x0",
--     scale    = 1,
-- })
