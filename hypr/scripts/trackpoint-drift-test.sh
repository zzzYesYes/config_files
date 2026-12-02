#!/usr/bin/env bash
# trackpoint-drift-test.sh — measure net pointer drift while you are NOT touching it.
#
# Samples the Hyprland cursor position and reports net displacement vs. total
# path length. A large path with a small net delta means hand movement; a small
# path with a consistent one-directional delta means real drift.
#
# With --series it also prints net dx per minute, which distinguishes a
# CONSTANT bias (same delta every minute) from HYSTERESIS (big delta right
# after using the stick, decaying to zero) — very different root causes.
#
# usage: trackpoint-drift-test.sh [seconds] [interval] [--series]
#        trackpoint-drift-test.sh 600            # 10 min, 0.5 s samples
#        trackpoint-drift-test.sh 600 1 --series # 10 min, per-minute breakdown
set -uo pipefail

DUR=${1:-600}
STEP=${2:-0.5}
SERIES=false
for a in "$@"; do [ "$a" = "--series" ] && SERIES=true; done
case "$DUR" in --*) DUR=600; STEP=0.5;; esac
case "$STEP" in --*) STEP=0.5;; esac

sig=${HYPRLAND_INSTANCE_SIGNATURE:-}
[ -z "$sig" ] && sig=$(ls "/run/user/$(id -u)/hypr/" 2>/dev/null | head -1)
[ -z "$sig" ] && { echo "no Hyprland instance found" >&2; exit 2; }
export HYPRLAND_INSTANCE_SIGNATURE=$sig

pos() { hyprctl cursorpos 2>/dev/null | tr -d ' '; }

[ -z "$(pos)" ] && { echo "hyprctl cursorpos failed" >&2; exit 2; }

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

echo "sampling ${DUR}s at ${STEP}s — DO NOT touch the pointer or trackpad"
end=$(( $(date +%s) + DUR ))
while [ "$(date +%s)" -lt "$end" ]; do
    printf '%s %s\n' "$(date +%s)" "$(pos)" >> "$tmp"
    sleep "$STEP"
done

awk -v want_series="$SERIES" '
BEGIN { FS = "[ ,]+"; prev_x = -1 }
{
    ts = $1 + 0; x = $2 + 0; y = $3 + 0
    if (NR == 1) { ts0 = ts; x0 = x; y0 = y; px = x; py = y; minx = x; maxx = x; next }

    dx = x - px; dy = y - py
    ax = (dx < 0 ? -dx : dx); ay = (dy < 0 ? -dy : dy)
    path += ax + ay
    if (ax > maxstep) maxstep = ax
    if (ay > maxstep) maxstep = ay
    if (x < minx) minx = x
    if (x > maxx) maxx = x

    bucket = int((ts - ts0) / 60)
    bdx[bucket] += dx
    bcount[bucket]++

    px = x; py = y; lastx = x; lasty = y; lastts = ts
}
END {
    ndx = lastx - x0; ndy = lasty - y0
    printf "samples      : %d over %d s\n", NR, lastts - ts0
    printf "net dx       : %d px\n", ndx
    printf "net dy       : %d px\n", ndy
    printf "path length  : %d px\n", path
    printf "largest step : %d px\n", maxstep
    printf "x range      : %d .. %d\n", minx, maxx
    if (minx <= 1)
        printf "WARNING      : cursor reached the left screen edge — drift may be truncated\n"

    if (want_series == "true") {
        printf "\nper-minute net dx:\n"
        for (b = 0; b <= bucket; b++)
            if (bcount[b] > 0) printf "  minute %2d  %+6d px  (%d samples)\n", b, bdx[b], bcount[b]
        print ""
    }

    if (maxstep > 40) {
        print  "NOTE         : large steps detected — pointer was moved by hand"
        print  "VERDICT      : inconclusive (human input); rerun without touching the pointer"
        exit
    }
    if ((ndx < 0 ? -ndx : ndx) >= 5 && path < (ndx < 0 ? -ndx : ndx) * 4 + 200)
        printf "VERDICT      : consistent drift to the %s\n", (ndx < 0 ? "LEFT" : "RIGHT")
    else if ((ndy < 0 ? -ndy : ndy) >= 5 && path < (ndy < 0 ? -ndy : ndy) * 4 + 200)
        printf "VERDICT      : consistent drift %s\n", (ndy < 0 ? "UP" : "DOWN")
    else
        print  "VERDICT      : no clear one-directional drift"
}' "$tmp"
