-- ~/.config/caelestia/hypr-vars.lua
-- Raccourcis Caelestia remappés sur tes anciennes habitudes JaKooLit

return {
    -- Bureau suivant/précédent : gérés dans hypr-user.lua (restent sur l'écran actuel)
    kbNextWs = "", kbPrevWs = "", kbMoveWinToWsNext = "", kbMoveWinToWsPrev = "",
    -- Touchpad
    touchpadScrollFactor  = 0.8,   -- vitesse du scroll (défaut Caelestia : 0.3)
    workspaceSwipeFingers = 3,     -- swipe 3 doigts gauche/droite = changer de bureau

    -- Applis
    terminal     = "kitty",
    fileExplorer = "thunar",
    editor       = "kitty -e nvim",

    -- Applis : raccourcis
    kbTerminal = "SUPER + Return",          -- avant : Super+T
    kbBrowser  = "SUPER + S",               -- Firefox (avant : Super+W)
    kbEditor   = "SUPER + N",               -- Neovim (libère Super+C pour Claude Code)
    kbLauncher = "SUPER + SUPER_L",         -- tap Super seul

    -- Fenêtres
    kbWindowFullscreen         = { "SUPER + F", "CTRL + SUPER + F" },
    kbWindowBorderedFullscreen = "SUPER + ALT + F",   -- "maximiser"
    kbToggleWindowFloating     = "SUPER + Space",
    kbToggleGroup              = "SUPER + G",
    kbUngroup                  = "SUPER + CTRL + H",  -- sortir du groupe

    -- Libère Super + - (touche 6 en AZERTY) et Super + = pour les workspaces
    kbWindowDecreaseWidth  = "SUPER + ALT + Left",
    kbWindowIncreaseWidth  = "SUPER + ALT + Right",
    kbWindowDecreaseHeight = "SUPER + ALT + Up",
    kbWindowIncreaseHeight = "SUPER + ALT + Down",

    -- Workspaces (mêmes modificateurs qu'avant)
    kbMoveWinToWs       = "SUPER + SHIFT",   -- déplacer + suivre
    kbMoveWinToWsSilent = "SUPER + CTRL",    -- déplacer sans suivre
    kbGoToWsGroup       = "SUPER + ALT",

    -- Workspaces spéciaux
    kbSpecialWs          = "SUPER + U",
    kbMoveWinToWsSpecial = "SUPER + SHIFT + U",
    kbCommunicationWs    = "SUPER + D",      -- bureau communication

    -- Panneaux / utilitaires
    kbShowSidebar  = "SUPER + SHIFT + N",       -- notifications (Super+N = Neovim)
    kbClipboard    = "SUPER + ALT + V",
    kbClipboardDel = "SUPER + CTRL + ALT + V",
    kbEmoji        = "SUPER + ALT + E",         -- libère Super+. pour workspace suivant

    -- Captures Caelestia déplacées (les tiennes sont dans hypr-user.lua)
    kbScreenshot       = "SUPER + ALT + Print",
    kbScreenshotFreeze = "SUPER + CTRL + SHIFT + S",
    kbScreenshotRegion = "SUPER + SHIFT + ALT + S",
}
