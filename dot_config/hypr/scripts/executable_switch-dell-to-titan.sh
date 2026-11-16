#!/usr/bin/env bash
# Reliably wake the Dell U2723QE and switch it to Titan's DisplayPort input.
# The monitor can retain EDID/link detection while its DDC interface is asleep
# on Aurora's HDMI input, so a one-shot setvcp may fail before writing.

set -u

readonly MODEL="DELL U2723QE"
readonly INPUT_TITAN="0x0f"
readonly POWER_ON="0x01"
readonly ATTEMPTS=5
readonly LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/dell-monitor-input.lock"

notify_success() {
    notify-send -t 2500 "Dell monitor" "Switched to Titan (DisplayPort)." 2>/dev/null || true
}

log() {
    logger -t switch-dell-to-titan -- "$*"
}

ensure_titan_output_on() {
    local dpms_status
    dpms_status=$(hyprctl monitors all -j 2>/dev/null |
        jq -r '.[] | select(.name == "DP-2") | .dpmsStatus' 2>/dev/null)

    # Dispatching DPMS-on for an already-on output can force a modeset that
    # briefly blanks every monitor. Only wake the compositor output when its
    # authoritative state explicitly says it is off.
    if [[ $dpms_status == false ]]; then
        log "Hyprland DP-2 is DPMS-off; enabling it before DDC recovery"
        hyprctl dispatch 'hl.dsp.dpms("on DP-2")' >/dev/null 2>&1 || true
        sleep 1
    fi
}

alert_failure() {
    local message=$1

    # Use independent channels: a persistent notification, compositor OSD on
    # Titan's primary MSI, and a durable dialog launched outside this process.
    notify-send -u critical -t 0 -i dialog-error \
        "Dell monitor switch FAILED" "$message" 2>/dev/null || true
    swayosd-client --monitor DP-1 --custom-icon dialog-error \
        --custom-message "Dell switch to Titan FAILED" >/dev/null 2>&1 || true
    systemd-run --user --collect --quiet \
        --unit="dell-monitor-switch-failure-$$" -- \
        zenity --error --title="Dell monitor switch FAILED" \
        --text="$message" >/dev/null 2>&1 || true
}

# Serialize both Titan and Aurora macros so DDC transactions cannot interleave.
exec 9>"$LOCK_FILE"
if ! flock -w 75 9; then
    log "failed: timed out waiting for another input switch"
    alert_failure "Could not switch to Titan: another monitor switch did not finish."
    exit 1
fi

# Keep Hyprland's output enabled before asking the physical monitor to wake,
# without modesetting an output that is already on.
ensure_titan_output_on

# `detect --brief` reports the I2C bus even when it labels the Dell invalid.
# Use that bus as a fallback if model-based selection cannot communicate.
detect_output=$(timeout 15 ddcutil detect --brief 2>&1 || true)
bus=$(awk '
    /I2C bus:/ { candidate=$NF }
    /Monitor:.*DEL:DELL U2723QE/ {
        sub("/dev/i2c-", "", candidate)
        print candidate
        exit
    }
' <<<"$detect_output")

run_ddc() {
    local selector=$1
    shift

    if [[ $selector == model ]]; then
        timeout 15 ddcutil --model "$MODEL" "$@"
    elif [[ -n $bus ]]; then
        timeout 15 ddcutil --bus "$bus" "$@"
    else
        return 1
    fi
}

force_set() {
    local feature=$1
    local value=$2
    local selector

    # Pin MCCS to avoid the xDF version query that failed during the incident.
    # The monitor does not reliably support setvcp verification, so verify with
    # an explicit getvcp read after both writes instead.
    for selector in model bus; do
        run_ddc "$selector" \
            --mccs 2.2 --skip-ddc-checks --noverify \
            setvcp "$feature" "$value" >/dev/null 2>&1 && return 0
    done
    return 1
}

read_state() {
    local selector output
    for selector in model bus; do
        if output=$(run_ddc "$selector" getvcp 60 D6 --brief 2>&1); then
            printf '%s\n' "$output"
            return 0
        fi
    done
    return 1
}

for ((attempt = 1; attempt <= ATTEMPTS; attempt++)); do
    # A wake write can apply even when ddcutil reports a transition-time error.
    force_set D6 "$POWER_ON" || true
    sleep 1
    force_set 60 "$INPUT_TITAN" || true
    sleep 1

    # Switching away from an inactive HDMI input can put the Dell back into D6
    # x04 shortly after an initially successful read. Wake it again after the
    # input change, then require two matching reads across a settling interval.
    ensure_titan_output_on
    force_set D6 "$POWER_ON" || true
    sleep 3

    state=$(read_state || true)
    input_state=$(awk '$1 == "VCP" && $2 == "60" { print; exit }' <<<"$state")
    power_state=$(awk '$1 == "VCP" && $2 == "D6" { print; exit }' <<<"$state")
    if [[ $input_state == *"x0f"* || $input_state == *"x0F"* ]] &&
       [[ $power_state == *"x01"* ]]; then
        sleep 5
        stable_state=$(read_state || true)
        stable_input=$(awk '$1 == "VCP" && $2 == "60" { print; exit }' <<<"$stable_state")
        stable_power=$(awk '$1 == "VCP" && $2 == "D6" { print; exit }' <<<"$stable_state")
        if [[ $stable_input == *"x0f"* || $stable_input == *"x0F"* ]] &&
           [[ $stable_power == *"x01"* ]]; then
            log "success: Titan DP-1 selected and monitor stable/on (attempt $attempt)"
            notify_success
            exit 0
        fi
        state=$stable_state
    fi

    log "retry $attempt/$ATTEMPTS: state=${state//$'\n'/; }"
    ensure_titan_output_on
    sleep 2
done

log "failed after $ATTEMPTS attempts"
alert_failure "The Dell did not report Titan DP-1/on after $ATTEMPTS recovery attempts. Check its power and cable."
exit 1
