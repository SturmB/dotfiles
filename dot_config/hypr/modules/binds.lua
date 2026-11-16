---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "ghostty"
local fileManager = "dolphin"
local menu        = "vicinae toggle"


---------------------
---- KEYBINDINGS ----
---------------------

-- Omarchy-style keybindings — https://learn.omacom.io/2/the-omarchy-manual/53/hotkeys
local mainMod = "SUPER"

-- ── Show keybindings ──
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd('wofi -d --prompt "Keybindings" < ~/.config/hypr/keybindings.txt'))

-- ── Navigating ──
hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("pidof wlogout && pkill wlogout || wlogout -p layer-shell"))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("~/.local/bin/hyprlock-logged"))
hl.bind(mainMod .. " + W", hl.dsp.window.close())
-- Close all windows
hl.bind("CTRL + ALT + Delete", function()
    for _, w in ipairs(hl.get_windows()) do
        hl.dispatch(hl.dsp.window.close({ window = w }))
    end
end)
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
-- Float + pin in one press
hl.bind(mainMod .. " + O", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.pin())
end)
hl.bind(mainMod .. " + F",       hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Move focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "d" }))

-- Swap windows
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "d" }))

-- Resize windows
hl.bind(mainMod .. " + equal",         hl.dsp.window.resize({ x =  30, y =   0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + minus",         hl.dsp.window.resize({ x = -30, y =   0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + equal", hl.dsp.window.resize({ x =   0, y =  30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.window.resize({ x =   0, y = -30, relative = true }), { repeating = true })

-- Workspaces + move window to workspace
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end
hl.bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + Tab",  hl.dsp.focus({ workspace = "previous" }))

-- Move workspace to other monitor
hl.bind(mainMod .. " + SHIFT + ALT + left",  hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + ALT + right", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + ALT + up",    hl.dsp.workspace.move({ monitor = "u" }))
hl.bind(mainMod .. " + SHIFT + ALT + down",  hl.dsp.workspace.move({ monitor = "d" }))

-- Window grouping
hl.bind(mainMod .. " + G",         hl.dsp.group.toggle())
hl.bind(mainMod .. " + ALT + G",   hl.dsp.window.move({ out_of_group = true }))
hl.bind(mainMod .. " + ALT + Tab", hl.dsp.group.next())
for i = 1, 4 do
    hl.bind(mainMod .. " + ALT + " .. i, hl.dsp.group.active({ index = i }))
end
hl.bind(mainMod .. " + ALT + left",  hl.dsp.window.move({ into_group = "l" }))
hl.bind(mainMod .. " + ALT + right", hl.dsp.window.move({ into_group = "r" }))
hl.bind(mainMod .. " + ALT + up",    hl.dsp.window.move({ into_group = "u" }))
hl.bind(mainMod .. " + ALT + down",  hl.dsp.window.move({ into_group = "d" }))
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.focus({ direction = "d" }))

-- Scratchpad
hl.bind(mainMod .. " + S",       hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Zoom
hl.bind(mainMod .. " + CTRL + Z", function()
    hl.config({ cursor = { zoom_factor = (hl.get_config("cursor.zoom_factor") or 1) + 0.5 } })
end)
hl.bind(mainMod .. " + CTRL + ALT + Z", function()
    hl.config({ cursor = { zoom_factor = 1 } })
end)

-- Cycle monitor scaling
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("~/.config/hypr/scripts/cycle-scale.sh"))

-- Scroll through workspaces with mouse
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse move/resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ── System Controls ──
hl.bind(mainMod .. " + CTRL + A", hl.dsp.exec_cmd("pavucontrol"))
hl.bind(mainMod .. " + CTRL + B", hl.dsp.exec_cmd(terminal .. " -e bluetui"))
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd(terminal .. " -e nmtui"))
hl.bind(mainMod .. " + CTRL + T", hl.dsp.exec_cmd(terminal .. " -e btop"))

-- ── 1Password ──
hl.bind("CTRL + SHIFT + Space", hl.dsp.exec_cmd("1password --quick-access"))

-- ── App Launches ──
hl.bind(mainMod .. " + Return",         hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("zen-browser"))
hl.bind(mainMod .. " + SHIFT + F",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + O",      hl.dsp.exec_cmd("obsidian"))
hl.bind(mainMod .. " + SHIFT + D",      hl.dsp.exec_cmd(terminal .. " -e lazydocker"))
-- Yubico Authenticator. 7.5.0's tray item is menu-only and Waybar renders an
-- empty menu for it, so the tray icon cannot open the window; the script drives
-- the app's own "Show window" / "Hide window" DBusMenu item instead.
hl.bind(mainMod .. " + Y",              hl.dsp.exec_cmd("~/.config/hypr/scripts/yubico-authenticator.sh"))

-- ── Clipboard ──
hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --watch cliphist store")
end)
hl.bind(mainMod .. " + CTRL + V", hl.dsp.exec_cmd("cliphist list | wofi -d | cliphist decode | wl-copy"))

-- ── Emoji Picker ──
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd("smile"))

-- ── Capture ──
local sattyOut = "~/Pictures/Screenshots/%Y-%m/Screenshot_%Y%m%d_%H%M%S.png"
local sattyArgs = "satty -f - -o " .. sattyOut .. " --copy-command wl-copy --early-exit --disable-notifications"
local mkShotDir = "mkdir -p ~/Pictures/Screenshots/$(date +%Y-%m)"
hl.bind("Print",              hl.dsp.exec_cmd(mkShotDir .. " && grimblast save area - | " .. sattyArgs))
hl.bind("SHIFT + Print",      hl.dsp.exec_cmd(mkShotDir .. " && grimblast save screen - | " .. sattyArgs))
hl.bind("ALT + Print",        hl.dsp.exec_cmd("~/.config/hypr/scripts/record.sh"))
hl.bind("CTRL + Print",       hl.dsp.exec_cmd(mkShotDir .. " && sleep 3 && grim -c - | " .. sattyArgs))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("hyprpicker -a"))

-- ── Notifications (swaync) ──
hl.bind(mainMod .. " + comma",         hl.dsp.exec_cmd("swaync-client --close-latest"))
hl.bind(mainMod .. " + SHIFT + comma", hl.dsp.exec_cmd("swaync-client --close-all"))
hl.bind(mainMod .. " + CTRL + comma",  hl.dsp.exec_cmd("swaync-client --toggle-dnd"))
hl.bind(mainMod .. " + ALT + comma",   hl.dsp.exec_cmd("swaync-client --toggle-panel"))

-- ── Screen Annotation (Wayscriber) ──
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("wayscriber --daemon-toggle"))

-- hyprwhspr — Toggle mode (added by hyprwhspr setup)
-- Press once to start, press again to stop
hl.bind("SUPER + ALT + D", hl.dsp.exec_cmd("/usr/lib/hyprwhspr/config/hyprland/hyprwhspr-tray.sh record"),
    { description = "Speech-to-text" })

-- ── Style / Toggles ──
hl.bind(mainMod .. " + BackSpace", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.exec_cmd("killall -SIGUSR1 waybar"))
-- Restart waybar: just kill it — waybar-respawn.sh brings it back + kicks the
-- tray apps. Do NOT spawn waybar here too, or it races a double instance.
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("/home/kerban/.config/waybar/scripts/launch.sh"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("killall -q waybar"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("~/.config/hypr/scripts/restart-tray-apps.sh"))
hl.bind(mainMod .. " + CTRL + N",  hl.dsp.exec_cmd("pkill gammastep || gammastep -O 4500"))
hl.bind(mainMod .. " + CTRL + I",  hl.dsp.exec_cmd("pkill -SIGUSR1 hypridle || true"))

-- ── Monitor Input Switching (DDC/CI) ──
hl.bind(mainMod .. " + CTRL + ALT + SHIFT + F12",
    hl.dsp.exec_cmd('flock -w 75 "${XDG_RUNTIME_DIR:-/tmp}/dell-monitor-input.lock" ddcutil --model "DELL U2723QE" setvcp 60 0x11')) -- Aurora (Dell HDMI-1)
hl.bind(mainMod .. " + CTRL + ALT + SHIFT + F11",
    hl.dsp.exec_cmd("~/.config/hypr/scripts/switch-dell-to-titan.sh"),
    { locked = true, description = "Wake Dell and switch to Titan DP-1" })

-- ── Volume and brightness via SwayOSD ──
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("swayosd-client --output-volume raise"),      { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("swayosd-client --output-volume lower"),      { repeating = true, locked = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),  { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("swayosd-client --brightness raise"),          { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"),          { repeating = true, locked = true })

-- ── Media keys ──
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
