#!/usr/bin/env bash
# Manual StreamController recovery fallback.
#
# This no longer runs at login. The graphical-session lifecycle now stops these
# processes cleanly before Hyprland exits and restarts them with the new session.
# Keep this script only for an exceptional stale Flatpak helper, empty Main.json,
# or Stream Deck USB transport failure.
#
# Safe to run any time; every step is idempotent.

log() { printf '[streamcontroller-repair] %s\n' "$1"; }

SC_APP=com.core447.StreamController
SC_PAGES="$HOME/.var/app/$SC_APP/data/pages"

# 1. The systemd/D-Bus activation environment must be current BEFORE restarting
#    anything that caches it. hyprland.lua also runs this, but hl.exec_cmd is
#    async so ordering can't be relied on. Cheap and idempotent.
dbus-update-activation-environment --systemd --all

# 2. flatpak-session-helper keeps its start-time environment, so every
#    `flatpak-spawn --host hyprctl ...` from inside any flatpak talks to the dead
#    pre-logout compositor socket. StreamController's window grabber does this
#    ~5x/second and logged 5000+ failures in one session. Restarting the helper
#    re-activates it with the environment updated above.
log "restarting flatpak-session-helper"
systemctl --user restart flatpak-session-helper.service

# 3. StreamController. Two independent problems:
#    (a) the unit is left dead after a re-login (see the target note above);
#    (b) if the previous instance was killed while holding the Stream Deck, the
#        USB handle is unusable and the deck stays blank with
#        "TransportError: Failed to write feature report (-1)".
#    Order matters: the reset must happen while nothing holds the device.
log "stopping StreamController"
systemctl --user stop streamcontroller.service 2>/dev/null
flatpak kill "$SC_APP" 2>/dev/null
sleep 2

# A mid-save crash can truncate the page to 0 bytes -> blank deck that NO amount
# of USB resetting fixes. Restore the last-good layout while the app is stopped.
if [ ! -s "$SC_PAGES/Main.json" ] && [ -s "$SC_PAGES/backups/Main.json" ]; then
    log "Main.json is empty — restoring from backup"
    cp "$SC_PAGES/backups/Main.json" "$SC_PAGES/Main.json"
fi

# Stream Deck XL. Guarded so an unplugged deck isn't an error. usbreset takes
# VVVV:PPPP or BBB/DDD — NOT a /dev path.
if lsusb | grep -q '0fd9:006c'; then
    log "resetting Stream Deck XL"
    usbreset 0fd9:006c || log "usbreset failed (non-fatal)"
    sleep 2
else
    log "no Stream Deck attached, skipping reset"
fi

# Wait for waybar to own the tray watcher before starting: StreamController
# registers its SNI item once and never retries, so starting too early means no
# tray icon. Same race as 1Password / Vesktop / PIA. Cap at 10s.
for _ in $(seq 1 100); do
    busctl --user status org.kde.StatusNotifierWatcher &>/dev/null && break
    sleep 0.1
done

log "starting StreamController"
systemctl --user start streamcontroller.service
