#!/usr/bin/env bash
# Teams 채널 웹훅 알림 (herdr automations 및 셸에서 공용 사용)
# 사용법: teams-notify.sh "제목" "본문"
#
# 웹훅 URL: ~/.config/teams/webhook-url 파일(한 줄) 또는 $TEAMS_WEBHOOK_URL
#  - 이 파일/변수에는 실제 URL이 들어가므로 절대 리포에 커밋하지 않는다
#
# 페이로드 자동 분기:
#  - Power Automate "웹후크 요청 수신 시 채널에 게시" 워크플로 URL (logic.azure.com / workflow)
#      -> Adaptive Card 형식
#  - 구형 O365 커넥터 Incoming Webhook URL (webhook.office.com)
#      -> MessageCard 형식
# 강제 지정: TEAMS_NOTIFY_STYLE=adaptive|card
set -euo pipefail

TITLE="${1:-알림}"
TEXT="${2:-}"

URL_FILE="${HOME}/.config/teams/webhook-url"
URL="${TEAMS_WEBHOOK_URL:-}"
if [[ -z "$URL" && -r "$URL_FILE" ]]; then
  URL="$(grep -Eo 'https://[^[:space:]]+' "$URL_FILE" | tail -n 1 || true)"
fi
if [[ -z "$URL" ]]; then
  echo "teams-notify: 웹훅 URL 없음 (~/.config/teams/webhook-url 또는 TEAMS_WEBHOOK_URL)" >&2
  exit 1
fi
if [[ "$URL" != https://* ]]; then
  echo "teams-notify: URL은 https여야 함" >&2
  exit 1
fi
if [[ "$URL" == *'...'* ]]; then
  echo "teams-notify: 예시/불완전 URL 같음 — 실제 웹훅 URL을 넣으세요" >&2
  exit 1
fi

HOST_TAG="$(hostname -s 2>/dev/null || echo unknown)"

STYLE="${TEAMS_NOTIFY_STYLE:-}"
if [[ -z "$STYLE" ]]; then
  case "$URL" in
    *webhook.office.com*) STYLE="card" ;;
    *logic.azure.com*|*workflow*|*powerautomate*|*powerplatform.com*) STYLE="adaptive" ;;
    *) STYLE="card" ;;
  esac
fi

if [[ "$STYLE" == "adaptive" ]]; then
  PAYLOAD="$(jq -n --arg t "$TITLE" --arg x "$TEXT" --arg h "$HOST_TAG" \
    '{ type:"message",
       attachments:[{ contentType:"application/vnd.microsoft.card.adaptive",
         content:{ type:"AdaptiveCard", version:"1.4",
           body:[
             { type:"TextBlock", size:"Large", weight:"Bolder", text:$t },
             { type:"TextBlock", isSubtle:true, spacing:"None", text:$h },
             { type:"TextBlock", wrap:true, text:$x }
           ] } }] }')"
else
  PAYLOAD="$(jq -n --arg t "$TITLE" --arg x "$TEXT" --arg h "$HOST_TAG" \
    '{ "@type":"MessageCard", "@context":"http://schema.org/extensions",
       summary:$t, themeColor:"0076D7",
       sections:[{ activityTitle:$t, activitySubtitle:$h, text:$x }] }')"
fi

curl -fsS -m 10 -H 'Content-Type: application/json' -d "$PAYLOAD" "$URL" >/dev/null
