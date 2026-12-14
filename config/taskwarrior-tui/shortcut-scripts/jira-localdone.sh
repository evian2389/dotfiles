#!/usr/bin/env bash
# taskwarrior-tui F: R-style report plus locally done (+localdone) Jira tasks.
exec "$(dirname "$0")/recent-completed.sh" --with-localdone
