-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/
hl.on("hyprland.start", function()
    -- Propagate the new Wayland environment before starting the graphical-session
    -- lifecycle. The helper is synchronous internally, so D-Bus/systemd services cannot
    -- start with the previous Hyprland instance signature. hyprland-session.target pulls
    -- graphical-session.target up; the shutdown hook below releases it again on logout.
    hl.exec_cmd("~/.config/hypr/scripts/session-start.sh")
    -- Watch the Dell U2723QE KVM's Stream Deck XL USB reconnect. The watchdog
    -- starts the sole StreamController service only if hotplug left it failed.
    hl.exec_cmd("~/.config/hypr/scripts/streamcontroller-usb-watchdog.sh")

    -- waybar wrapped in a respawn loop — it periodically SIGSEGVs in libgdk-3
    -- (GTK3/Wayland event-dispatch bug). The script restarts it and re-kicks the
    -- tray apps on each crash. See ~/.config/hypr/scripts/waybar-respawn.sh.
    hl.exec_cmd("~/.config/hypr/scripts/waybar-respawn.sh")
    -- hyprpaper replaced by Azote — see Hyprland Wallpaper Setup note
    hl.exec_cmd("~/.azotebg-hyprland")
    hl.exec_cmd("swaync")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("swayosd-server")
    -- Wake up ksecretd via the PAM-provided socket so org.freedesktop.secrets
    -- (KWallet's Secret Service bridge) is on the bus before clients like 1Password start.
    -- KDE/GNOME do this via /etc/xdg/autostart/pam_kwallet_init.desktop; Hyprland doesn't.
    hl.exec_cmd("/usr/lib/pam_kwallet_init")

    -- Apps
    -- 1Password (Electron) creates its tray icon once at startup and doesn't retry
    -- if org.kde.StatusNotifierWatcher isn't on the bus yet. Because waybar (which
    -- owns that name) and 1password both launch at the same moment, this is a race —
    -- lost after logout/login (warm cache), usually won on a cold reboot.
    -- Wait for the watcher to exist before launching.
    -- Keep the explicit `bash -c`: `&>` is a bashism and hl.exec_cmd only guarantees `sh -c`.
    hl.exec_cmd("bash -c 'until busctl --user status org.kde.StatusNotifierWatcher &>/dev/null; do sleep 0.1; done; exec 1password --silent'")
    -- Cachy-Update registers its tray item once and exits if Waybar's watcher is
    -- not ready. This watcher wait was accidentally omitted in the Lua migration.
    hl.exec_cmd("bash -c 'until busctl --user status org.kde.StatusNotifierWatcher &>/dev/null; do sleep 0.1; done; exec arch-update --tray'")
    -- Polychromatic ships an XDG autostart entry, but bare Hyprland leaves
    -- xdg-desktop-autostart.target inactive. Use its official helper so the app's
    -- tray.autostart preference remains authoritative, after Waybar owns the watcher.
    hl.exec_cmd("bash -c 'until busctl --user status org.kde.StatusNotifierWatcher &>/dev/null; do sleep 0.1; done; exec polychromatic-helper --autostart'")
    -- Yubico Authenticator (Flutter) exports its StatusNotifierItem once at startup
    -- and never retries, so it has the same watcher race as the apps above: at
    -- logout/login it launches alongside Waybar and the tray icon silently never
    -- appears (the item stays on the bus but is absent from
    -- RegisteredStatusNotifierItems). Wait for Waybar's watcher first.
    hl.exec_cmd("bash -c 'until busctl --user status org.kde.StatusNotifierWatcher &>/dev/null; do sleep 0.1; done; exec /opt/yubico-authenticator/authenticator --hidden'")
    hl.exec_cmd("dropbox")
    hl.exec_cmd("easyeffects --gapplication-service")
    -- Espanso is owned by Hyprland so it exits with this graphical session. Do not
    -- enable its lingering default.target user unit or add an XDG-autostart duplicate.
    hl.exec_cmd("espanso launcher")
    -- The Comet Pro KVM disconnects EVDEV devices on a Titan → Aurora → Titan
    -- switch. Watch Espanso's log and replace its stale worker after reconnect.
    hl.exec_cmd("~/.config/hypr/scripts/espanso-hotplug-watchdog.sh")
    -- Toolbox registers its tray item only at process startup; wait until Waybar
    -- owns the watcher. Keep the mixed-monitor XWayland scale override local to
    -- Toolbox so IDEs launched from it do not inherit a global JVM option.
    hl.exec_cmd("bash -c 'until busctl --user status org.kde.StatusNotifierWatcher &>/dev/null; do sleep 0.1; done; exec /usr/bin/jetbrains-toolbox --jvm-args=/home/kerban/.config/JetBrains/Toolbox/toolbox.vmoptions --minimize'")
    hl.exec_cmd("steam -silent")
    -- Vesktop — wait for the StatusNotifierWatcher before launching. Vesktop's
    -- package launcher follows the Electron major version shipped by vesktop-bin;
    -- keep the Ozone environment outside it so Wayland tray registration works.
    -- If waybar hasn't claimed the watcher yet, SNI registration may silently fail.
    hl.exec_cmd("bash -c 'until busctl --user status org.kde.StatusNotifierWatcher &>/dev/null; do sleep 0.1; done; exec env ELECTRON_OZONE_PLATFORM_HINT=auto /usr/bin/vesktop --start-minimized'")
    -- hl.exec_cmd("lan-mouse --daemon --capture-backend layer-shell")
    hl.exec_cmd("~/.config/hypr/scripts/pia-launch.sh")
    hl.exec_cmd("udiskie --tray")
    hl.exec_cmd("vicinae server")

end)

-- Fallback for direct compositor exits. The normal wlogout path stops this target
-- synchronously before dispatching exit; this hook covers other graceful shutdown paths.
-- The target has StopWhenUnneeded=yes, and session-only services use PartOf= so they stop
-- while the compositor is still completing shutdown. Persistent Lerd/Hermes units are not
-- part of this target and remain alive under the lingering user manager.
hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user stop hyprland-session.target")
end)
