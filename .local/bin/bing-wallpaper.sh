#!/usr/bin/env bash
# Bing daily wallpapers -> random pick for swaywardlock background reload-cmd.
# Uses the official Bing API (reachable since the LGE CA is trusted in the system store).
# Usage: bing-wallpaper.sh            (echo random path now; kick off sync in background if due)
#        bing-wallpaper.sh --sync     (download all pending, foreground)
#        bing-wallpaper.sh --pick     (echo one random path only)
set -u
DIR="$HOME/Pictures/wallpapers"
STAMP="$DIR/.bing-last-sync"
MARKETS=(ko-KR en-US ja-JP)          # 3 markets x 16 days, deduped by image id
SYNC_INTERVAL=$((6 * 3600))          # re-check feeds at most every 6h

sync() {
    local market idx url id out
    for market in "${MARKETS[@]}"; do
        for idx in 0 8; do
            for url in $(curl -sm 6 "https://www.bing.com/HPImageArchive.aspx?format=js&mkt=$market&n=8&idx=$idx" 2>/dev/null |
                         jq -r '.images[]?.url // empty' 2>/dev/null); do
                id=${url#*id=OHR.}; id=${id%%_1920x1080*}; id=${id%%_1080x1920*}; id=${id%%_UHD*}
                [ -n "$id" ] || continue
                out="$DIR/bing-${id}.jpg"
                [ -f "$out" ] && continue
                curl -sfm 30 -o "$out.part" "https://www.bing.com/th?id=OHR.${id}_UHD.jpg" \
                    && mv "$out.part" "$out" || rm -f "$out.part"
            done
        done
    done
    touch "$STAMP"
}

pick() {
    local file
    file=$(find "$DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.png' \) 2>/dev/null | shuf -n 1)
    echo "${file:-$DIR/swaywardlock-demo-wall.png}"
}

due() {
    [ ! -f "$STAMP" ] || [ $(( $(date +%s) - $(stat -c %Y "$STAMP") )) -ge $SYNC_INTERVAL ]
}

case "${1:-}" in
    --sync) sync ;;
    --pick) pick ;;
    *)      pick; due && (sync >/dev/null 2>&1 &) ;;
esac
