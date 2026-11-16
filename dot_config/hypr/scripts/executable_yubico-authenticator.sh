#!/usr/bin/env bash
# Toggle the Yubico Authenticator window.
#
# Yubico Authenticator 7.5.0 replaced its Linux tray integration with a menu-only
# StatusNotifierItem: its Activate and ContextMenu methods do nothing, and the
# window can only be shown from the tray menu's "Show window" item. Waybar 0.16.0
# requests that menu's layout at the wrong object path, so the tray icon is inert
# on this machine (Alexays/Waybar#5477, comment with the D-Bus trace).
#
# This script drives the app's own DBusMenu action instead of the tray:
#   app running       -> click its "Show window" / "Hide window" item
#   app not running   -> start it with the window visible
#
# Menu item ids are pointers that change on every app start, so the id is resolved
# from a live GetLayout each time; only the label is stable.

set -u

APP=/opt/yubico-authenticator/authenticator

# The tray item registers as org.kde.StatusNotifierItem-<pid>-1.
name=""
for pid in $(pgrep -f "^${APP}($|[[:space:]])" 2>/dev/null); do
    if busctl --user status "org.kde.StatusNotifierItem-${pid}-1" &>/dev/null; then
        name="org.kde.StatusNotifierItem-${pid}-1"
        break
    fi
done

if [ -z "$name" ]; then
    exec "$APP"
fi

layout=$(gdbus call -e -d "$name" -o /StatusNotifierItem/Menu \
    -m com.canonical.dbusmenu.GetLayout -- 0 -1 '[]' 2>/dev/null) || exit 0

# Layout text looks like:
#   (1998740336, {'enabled': <true>, 'visible': <true>, 'label': <'Show window'>}, @av [])
id=$(printf '%s' "$layout" |
    grep -oP "\(\K\d+(?=, \{[^}]*'label': <'(?:Show|Hide) window'>)" | head -1)

# Never launch a second instance just because the menu was unavailable.
[ -n "$id" ] || exit 0

exec gdbus call -e -d "$name" -o /StatusNotifierItem/Menu \
    -m com.canonical.dbusmenu.Event -- "$id" clicked '<int32 0>' 0 >/dev/null
