#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || ! "$1" =~ ^[[:xdigit:]]{8}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{12}$ ]]; then
    echo "Select exactly one task to open its URL." >&2
    exit 2
fi

task_url="$(
    task "$1" export | python3 -c '
import json
import sys
from urllib.parse import urlsplit

records = json.load(sys.stdin)
if len(records) != 1:
    sys.exit("Selected Taskwarrior task was not found.")

url = (records[0].get("taskurl") or records[0].get("jiraurl") or "").strip()
try:
    parsed = urlsplit(url)
    hostname = parsed.hostname
    _ = parsed.port
except ValueError:
    sys.exit("Selected task contains a malformed URL.")

if (
    parsed.scheme not in ("http", "https")
    or not hostname
    or parsed.username is not None
    or parsed.password is not None
):
    sys.exit("Selected task does not contain a valid HTTP(S) URL.")

print(url)
'
)"

browser="$(command -v zen-browser)" || {
    echo "Zen Browser executable 'zen-browser' was not found." >&2
    exit 127
}
nohup "$browser" --new-tab "$task_url" >/dev/null 2>&1 </dev/null &
