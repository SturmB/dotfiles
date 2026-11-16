--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.layer_rule({
  match = { namespace = "vicinae" },
  name = "vicinae-blur",
  blur = true,
  ignore_alpha = 0,
})

-- Espanso restarts after USB-switch keyboard reconnects. Its short-lived
-- modifier-state helper must receive focus to finish startup, but must not tile:
-- tiling it resizes normal windows and can dismiss a game's fullscreen state.
-- Do not add no_focus/no_initial_focus: that can stall modifier synchronization.
hl.window_rule({
    name  = "espanso-sync-helper",
    match = { class = "^Espanso\\.SyncTool$" },
    float = true,
    opacity = "0 override 0 override 0 override",
    no_anim = true,
    decorate = false,
    border_size = 0,
    no_shadow = true,
    no_blur = true,
})

-- Zoom annotation toolbar is an overlay, not a tiled meeting window.
hl.window_rule({
    name  = "zoom-annotation-toolbar",
    match = { class = "^zoom$", title = "^annotate_toolbar$" },
    float = true,
    decorate = false,
    border_size = 0,
    no_shadow = true,
    rounding = 0,
    no_anim = true,
    no_initial_focus = true,
})

-- Smile emoji picker
hl.window_rule({
    name   = "smile-emoji-picker",
    match  = { class = "^it\\.mijorus\\.smile$" },
    float  = true,
    center = true,
})

-- Satty screenshot annotation
hl.window_rule({
    name   = "satty-float",
    match  = { class = "^com\\.gabm\\.satty$" },
    float  = true,
    center = true,
})

-- PIA VPN — cap the tray popup height (XWayland, already floats)
hl.window_rule({
    name     = "pia-vpn-popup",
    match    = { class = "privateinternetaccess" },
    max_size = { 300, 500 },
})

-- JetBrains Toolbox — keep its default size and natural right-edge placement.
-- The process-local JVM option in the autostart command stabilizes XWayland
-- scaling across monitors. Toolbox settles partly over Waybar after each tray
-- restore, so make one delayed y-only correction; never resize, focus, or move
-- the cursor.
hl.window_rule({
    name  = "jetbrains-toolbox",
    match = { class = "^jetbrains-toolbox$" },
    float = true,
})

local toolboxMoveTimers = {}
hl.on("window.open", function(window)
    if window.class ~= "jetbrains-toolbox" then return end

    local address = window.address
    toolboxMoveTimers[address] = hl.timer(function()
        local current = hl.get_window("address:" .. address)
        if current and current.mapped then
            hl.dispatch(hl.dsp.window.move({
                x = current.at.x,
                y = 36,
                relative = false,
                window = current,
            }))
        end
        toolboxMoveTimers[address] = nil
    end, { timeout = 750, type = "oneshot" })
end)

-- Hyprland-run window rule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Allow tearing for games (reduces input lag)
-- Disabled 2026-07-18: this catch-all forced immediate (torn) scanout on EVERY
-- Steam game, overriding in-game V-Sync. Re-enable / narrow match.class per-game
-- if you want tearing back for specific low-latency titles.
-- hl.window_rule({
--     name      = "gaming-tearing",
--     match     = { class = "^(steam_app_.*)$" },
--     immediate = true,
-- })

-- Cyclopean: The Great Abyss (steam_app_2958790) — XWayland maps its window
-- off-screen (x=-3449, then re-placed at -2999 after the splash) so it's invisible.
-- ACTUAL FIX is the gamescope Steam launch option (see notes); under gamescope the
-- visible window is class 'gamescope', so this rule does NOT fire. Kept only as a
-- fallback: if you ever run WITHOUT gamescope, this forces the game on-screen
-- fullscreen instead of invisible. Safe to delete if you never run it bare.
hl.window_rule({
    name       = "cyclopean-fullscreen-fallback",
    match      = { class = "^(steam_app_2958790)$" },
    fullscreen = true,
})
