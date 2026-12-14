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

# taskwarrior-tui appends the selected task's UUID; pass through only flags.
args=()
for arg in "$@"; do
    if [[ ! "$arg" =~ ^[[:xdigit:]]{8}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{12}$ ]]; then
        args+=("$arg")
    fi
done

nohup "$terminal" \
    --hold \
    --title "Recent completed issues and tasks" \
    -e "$report" ${args[@]+"${args[@]}"} \
    >/dev/null 2>&1 </dev/null &
