#!/usr/bin/env bash
# Lock the screen now, then power the monitors off 5 minutes after the
# lock event - but only if the session is still locked by then; if the
# user already unlocked and is working, the pending timer is skipped.
# niri wakes the monitors on the next input automatically.
# SW_DPMS_DELAY overrides the 300 s default (diagnostics).
LOG="${SW_DPMS_LOG:-/tmp/lock-screen.log}"
log() { echo "$(date +%T) [$$] $*" >> "$LOG"; }
DIR="$(cd "$(dirname "$0")" && pwd)"
if pgrep -x swaywardlock > /dev/null 2>&1; then
    log "already locked - skip (a redundant swaywardlock attempt would wake the dpms'd monitors)"
    exit 0
fi
log "lock: spawning swaywardlock"
"$DIR/swaywardlock" -f
log "lock: swaywardlock returned, rc=$? (daemonized)"
# LG WMI(LGEX0820) emits a phantom key press on every display power-off, which
# niri treats as user activity and wakes the monitors ~0.1s later. Grab the
# device exclusively while locked so niri never sees it; the grabber releases
# itself when swaywardlock exits (the kernel also releases it on process death).
GLOG="${SW_GRAB_LOG:-/tmp/lgwmi-grab.log}"
if ! pgrep -f "$DIR/lgwmi-grab" > /dev/null 2>&1; then
    ( "$DIR/lgwmi-grab" >> "$GLOG" 2>&1 || sudo -n "$DIR/lgwmi-grab" >> "$GLOG" 2>&1 ) &
    log "lock: lgwmi-grab spawned pid=$!"
fi
DELAY="${SW_DPMS_DELAY:-300}"
(
    log "subshell: sleeping ${DELAY}s"
    sleep "$DELAY"
    if pgrep -x swaywardlock > /dev/null 2>&1; then
        log "subshell: still locked -> dpms off"
        niri msg action power-off-monitors >> "$LOG" 2>&1
        log "subshell: dpms done rc=$?"
    else
        log "subshell: skip - swaywardlock not running (unlocked)"
    fi
) &
log "lock: subshell spawned pid=$!"
