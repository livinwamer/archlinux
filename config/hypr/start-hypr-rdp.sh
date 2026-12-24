#!/usr/bin/env bash
set -u

TS_IP="100.105.13.6"
PORT="3389"
PHYS_OUT="HDMI-A-1"
LOG="/tmp/hypr-rdp.log"

# 1. Wait up to 30s for Tailscale IP
for _ in $(seq 1 30); do
    if ip -4 addr show | grep -q "$TS_IP"; then
        break
    fi
    sleep 1
done

# 2. Prevent duplicate instances
if pgrep -x hypr-rdp >/dev/null; then
    exit 0
fi

# 3. Start hypr-rdp in background
/usr/bin/hypr-rdp >"$LOG" 2>&1 &
RDP_PID=$!

# Cleanup cleanly if this script is killed
cleanup() {
    kill "$RDP_PID" >/dev/null 2>&1 || true
    hyprctl dispatch "hl.dsp.dpms(\"on\", \"$PHYS_OUT\")" >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM

# 4. Native Windows RDP behavior loop
active=0
while kill -0 "$RDP_PID" >/dev/null 2>&1; do
    if ss -tnH state established "( sport = :$PORT )" | grep -q ":$PORT"; then
        if [ "$active" -eq 0 ]; then
            hyprctl dispatch "hl.dsp.dpms(\"off\", \"$PHYS_OUT\")" >/dev/null 2>&1 || true
            active=1
        fi
    else
        if [ "$active" -eq 1 ]; then
            pgrep -x hyprlock >/dev/null || hyprlock &
            hyprctl dispatch "hl.dsp.dpms(\"on\", \"$PHYS_OUT\")" >/dev/null 2>&1 || true
            active=0
        fi
    fi
    sleep 1
done
