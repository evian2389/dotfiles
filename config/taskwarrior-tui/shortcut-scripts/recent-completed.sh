#!/usr/bin/env bash
set -euo pipefail

report="$HOME/.local/bin/taskwarrior-jira-resolved"
if [[ ! -x "$report" ]]; then
    echo "Report command is not executable: $report" >&2
    exit 127
fi

terminal="$(command -v alacritty)" || {
    echo "Alacritty executable was not found." >&2
    exit 127
}

nohup "$terminal" \
    --hold \
    --title "Recent completed issues and tasks" \
    -e "$report" \
    >/dev/null 2>&1 </dev/null &
