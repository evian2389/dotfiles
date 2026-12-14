#!/usr/bin/env bash
# Lock the screen now, then power the monitors off 5 minutes after the
# lock event - but only if the session is still locked by then; if the
# user already unlocked and is working, the pending timer is skipped.
# niri wakes the monitors on the next input automatically.
DIR="$(cd "$(dirname "$0")" && pwd)"
"$DIR/swaywardlock" -f
( sleep 300
  pgrep -x swaywardlock > /dev/null 2>&1 && niri msg action power-off-monitors
) &
