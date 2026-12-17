#!/usr/bin/env bash
# Super+Y toggles. Vicinae passes --show so a repeated launch never hides the app.
# Bypass Waybar's cached tray menu; the app exposes a live DBusMenu for each PID.
set -eu -o pipefail
app=/opt/yubico-authenticator/authenticator
mode=${1:---toggle}
case "$mode" in --show|--toggle) ;; *) exit 2 ;; esac

# Serialize the check and launch. A process can exist before its menu is ready.
exec 9>"${XDG_RUNTIME_DIR:?}/yubico-authenticator.lock"
flock -n 9 || exit 0
if ! pid=$(pgrep -o -u "$UID" -f "^${app}($|[[:space:]])"); then
    "$app" --shown 9>&- &
    pid=$!
    # Release the lock once the new process can be found by future invocations.
    for ((i=0; i<50; i++)); do
        [[ /proc/$pid/exe -ef $app ]] && break
        kill -0 "$pid" 2>/dev/null || break
        sleep .02
    done
    exec 9>&-
    wait "$pid"
    exit $?
fi

name="org.kde.StatusNotifierItem-$pid-1"
path=/StatusNotifierItem/Menu
# IDs are signed and change on restart. Request labels only, never icon data.
# Fail closed if the menu is unavailable; never spawn a second process.
for ((i=0; i<30; i++)); do
    if action=$(busctl --user --timeout=1s --json=short call "$name" "$path" \
        com.canonical.dbusmenu GetLayout iias 0 1 1 label 2>/dev/null |
        jq -er '.data[1][2][] | .data | select(.[1].label.data == "Show window" or .[1].label.data == "Hide window") | [.[0], .[1].label.data] | @tsv'); then
        IFS=$'\t' read -r id label <<<"$action"
        [[ $mode == --show && $label == 'Hide window' ]] && exit 0
        exec gdbus call -e -t 3 -d "$name" -o "$path" -m com.canonical.dbusmenu.Event \
            -- "$id" clicked '<int32 0>' 0 >/dev/null
    fi
    kill -0 "$pid" 2>/dev/null || break
    sleep .1
done
notify-send 'Yubico Authenticator' 'The running app did not provide a window action.'
exit 1
