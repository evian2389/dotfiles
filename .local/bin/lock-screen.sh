#!/usr/bin/env bash
# Lock the screen now, then power the monitors off 5 minutes after the
# lock event (independent of user input, unlike idle timers).
# niri wakes the monitors on the next input automatically.
DIR="$(cd "$(dirname "$0")" && pwd)"
"$DIR/swaywardlock" -f
( sleep 300 && niri msg action power-off-monitors ) &
