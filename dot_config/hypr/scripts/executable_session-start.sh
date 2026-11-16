#!/usr/bin/env bash
# Start the graphical-session lifecycle with the current Hyprland environment.
# Keep these operations in one process: hl.exec_cmd is asynchronous, so two
# separate calls would race and could start D-Bus services with stale values.

set -euo pipefail

dbus-update-activation-environment --systemd --all
exec systemctl --user start hyprland-session.target
