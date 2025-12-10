#!/bin/bash
# sendmsg_one_popup.sh
# Single-popup instance selection (hardcoded list). Evolution -> ntfy fallback. No jq.

# --------------------------
# CONFIG
# --------------------------
INSTANCES=(
  "91xxxxxxxxxx"   # 1 - default
  "91xxxxxxxxxx"   # 2
  "91xxxxxxxxxx"   # 3
  "91xxxxxxxxxx"   # 4
  "91xxxxxxxxxx"   # 5
)

DEFAULT_SENDER="91xxxxxxxxxx"
DEFAULT_RECIPIENT="120xxxxxxx@g.us"
EVOLUTION_URL="https://xxxxxx.com"
API_KEY="xxxxxx"
NTFY_TOPIC="xxxx"

UI_WIDTH=1000
UI_HEIGHT=520

# --------------------------
# helper: get clipboard (xclip/xsel)
# --------------------------
CLIP_CONTENT=""
if command -v xclip >/dev/null 2>&1; then
  CLIP_CONTENT=$(xclip -selection clipboard -o 2>/dev/null || echo "")
elif command -v xsel >/dev/null 2>&1; then
  CLIP_CONTENT=$(xsel --clipboard --output 2>/dev/null || echo "")
fi
CLIP_CONTENT=$(echo "$CLIP_CONTENT" | tr -d '\r' | cut -c1-2000)

# --------------------------
# Message input
# --------------------------
MESSAGE=$(zenity --entry --width="$UI_WIDTH" \
  --title="Send Message" \
  --text="Enter message text:" \
  --entry-text="$CLIP_CONTENT")
[ $? -ne 0 ] && exit

# --------------------------
# COMMENTED OUT: Fetch Instances (as requested)
# --------------------------
# INST_RAW=$(curl -s --location "$EVOLUTION_URL/instance/fetchInstances" --header "apikey: $API_KEY")
# INST_CLEAN=$(echo "$INST_RAW" | tr -d '\n' | tr -d '\r')
# if [ -z "$INST_CLEAN" ] || echo "$INST_CLEAN" | grep -qi '"error"' || echo "$INST_CLEAN" | grep -Eqi '"status"[[:space:]]*:[[:space:]]*[45][0-9]{2}'; then
#   zenity --question --width="$UI_WIDTH" \
#     --title="Couldn't fetch instances" \
#     --text="Fetching Evolution instances failed.\n\nDo you want to send the message via ntfy (topic: $NTFY_TOPIC) instead?"
#   if [ $? -eq 0 ]; then
#     NTFY_CODE=$(curl -s -o /dev/null -w "%{http_code}" -d "$MESSAGE" "https://ntfy.sh/$NTFY_TOPIC")
#     zenity --info --width="$UI_WIDTH" --title="Sent via ntfy" \
#       --text="Message sent via ntfy.\nStatus code: $NTFY_CODE"
#     exit 0
#   else
#     zenity --error --width="$UI_WIDTH" --title="Aborted" --text="Aborted because instances could not be fetched."
#     exit 1
#   fi
# fi

# --------------------------
# Hardcoded instance list display
# --------------------------
DISPLAY_TEXT="Available Instances:\n\n"
i=1
for inst in "${INSTANCES[@]}"; do
  DISPLAY_TEXT+="[$i]  $inst\n"
  ((i++))
done
DISPLAY_TEXT+="\nEnter instance number or full instance.\nIf input is BLANK → default ($DEFAULT_SENDER)"

INST_INPUT=$(zenity --entry --width="$UI_WIDTH" --height="$UI_HEIGHT" \
  --title="Select Instance" \
  --text="$DISPLAY_TEXT" \
  --entry-text="$DEFAULT_SENDER")
[ $? -ne 0 ] && exit

INPUT_TRIM=$(echo "$INST_INPUT" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

if [ -z "$INPUT_TRIM" ]; then
  SENDER="$DEFAULT_SENDER"
else
  if echo "$INPUT_TRIM" | grep -qE '^[0-9]+$'; then
    INDEX=$((INPUT_TRIM-1))
    if [ $INDEX -ge 0 ] && [ $INDEX -lt ${#INSTANCES[@]} ]; then
      SENDER="${INSTANCES[$INDEX]}"
    else
      SENDER="$DEFAULT_SENDER"
    fi
  else
    SENDER="$INPUT_TRIM"
  fi
fi

# --------------------------
# Recipient selection
# --------------------------
RECIPIENT_INPUT=$(zenity --entry --width="$UI_WIDTH" \
  --title="Recipient Number" \
  --text="Enter recipient.\nIf left as '91', default group is used.\nIf blank → send ONLY via ntfy." \
  --entry-text="91")
[ $? -ne 0 ] && exit

if [ -z "$RECIPIENT_INPUT" ]; then
    NTFY_CODE=$(curl -s -o /dev/null -w "%{http_code}" -d "$MESSAGE" "https://ntfy.sh/$NTFY_TOPIC")
    zenity --info --width="$UI_WIDTH" --title="Sent via ntfy Only" \
           --text="Recipient cleared.\nSent via ntfy only.\nStatus: $NTFY_CODE"
    exit 0
fi

if [ "$RECIPIENT_INPUT" = "91" ]; then
  RECIPIENT="$DEFAULT_RECIPIENT"
else
  RECIPIENT="$RECIPIENT_INPUT"
fi

# --------------------------
# Send via Evolution API
# --------------------------
EV_URL="$EVOLUTION_URL/message/sendText/$SENDER"
RAW_RESPONSE=$(curl -s --request POST --url "$EV_URL" \
  --header "Content-Type: application/json" \
  --header "apikey: $API_KEY" \
  --data "{
    \"number\": \"$RECIPIENT\",
    \"text\": \"$MESSAGE\"
  }")

RAW_RESPONSE_CLEAN=$(echo "$RAW_RESPONSE" \
  | tr -d '\n' | tr -d '\r' | sed 's/ //g')

IS_FAIL=false
FAIL_REASON=""

if [ -z "$RAW_RESPONSE_CLEAN" ]; then
  IS_FAIL=true ; FAIL_REASON="Empty response"
elif echo "$RAW_RESPONSE_CLEAN" | grep -qi '"error"'; then
  IS_FAIL=true ; FAIL_REASON="Contains error"
elif echo "$RAW_RESPONSE_CLEAN" | grep -qi '"status":400'; then
  IS_FAIL=true ; FAIL_REASON="HTTP 400"
elif echo "$RAW_RESPONSE_CLEAN" | grep -qi '"status":500'; then
  IS_FAIL=true ; FAIL_REASON="HTTP 500"
fi

# --------------------------
# Final output (Evolution success or ntfy fallback)
# --------------------------
if [ "$IS_FAIL" = false ]; then
    zenity --info --width="$UI_WIDTH" --title="Message Sent" \
      --text="Delivered via Evolution API.\n\nSender: $SENDER\nRecipient: $RECIPIENT\n\nResponse:\n$RAW_RESPONSE"
    exit 0
fi

NTFY_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
  -d "$MESSAGE" "https://ntfy.sh/$NTFY_TOPIC")

if [ "$NTFY_CODE" = "200" ] || [ "$NTFY_CODE" = "201" ]; then
  zenity --warning --width="$UI_WIDTH" --title="Fallback Used" \
    --text="Evolution failed ($FAIL_REASON).\nSent via ntfy.\n\nResponse:\n$RAW_RESPONSE"
else
  zenity --error --width="$UI_WIDTH" --title="Both Failed" \
    --text="Evolution failed ($FAIL_REASON) AND ntfy failed ($NTFY_CODE).\n\nResponse:\n$RAW_RESPONSE"
fi

exit 0
