#!/usr/bin/env bash
# 화면 해상도 메뉴 (fuzzel dmenu) — 포커스된 출력의 모드를 나열해 즉시 적용.
# 최상단: 1080p(회의실/TV용), 원본(preferred). 이후 전체 모드(현재/원본 표시).
set -euo pipefail

info="$(niri msg focused-output)"
out="$(gawk 'match($0, /\(([A-Za-z0-9-]+)\)$/, m) { print m[1]; exit }' <<<"$info")"

declare -A actions=()
entries=()

# 1080p 모드: 60Hz에 가장 가까운 것 선택
best1080="$(grep -oE '\b1920x1080@[0-9]+\.[0-9]+' <<<"$info" \
  | awk -v t=60 '{ v=substr($0, index($0,"@")+1); d=v-t; if(d<0)d=-d; if(m==""||d<md){md=d;m=$0} } END{ print m }')"

if [[ -n $best1080 ]]; then
    label="🖥 1080p · 회의실/TV용"
    actions[$label]="$best1080"
    entries+=("$label")
fi

label="🖥 원본 해상도 (preferred)"
actions[$label]="auto"
entries+=("$label")

while IFS= read -r line; do
    [[ $line =~ ([0-9]+x[0-9]+@[0-9]+\.[0-9]+) ]] || continue
    mode="${BASH_REMATCH[1]}"
    [[ $mode == "$best1080" ]] && continue
    tag=""
    [[ $line == *current* ]] && tag=" ●현재"
    [[ $line == *preferred* ]] && tag="$tag ★원본"
    new_label="${mode}${tag}"
    [[ -n ${actions[$new_label]:-} ]] && continue
    actions[$new_label]="$mode"
    entries+=("$new_label")
done < <(grep -E '^[[:space:]]+[0-9]+x[0-9]+@' <<<"$info")

sel="$(printf '%s\n' "${entries[@]}" | fuzzel --dmenu --prompt='해상도: ')" || exit 0
mode="${actions[$sel]:-}"
[[ -n $mode ]] || exit 0

if niri msg output "$out" mode "$mode"; then
    notify-send -a display-menu "화면 해상도" "$out → $mode"
else
    notify-send -u critical -a display-menu "화면 해상도 변경 실패" "$out → $mode"
fi
