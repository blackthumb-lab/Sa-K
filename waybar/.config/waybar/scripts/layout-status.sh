#!/usr/bin/env bash

if [ -f /tmp/hypr-gamemode.on ]; then
    echo '{"text": "   GAME", "class": "gamemode", "tooltip": "Game Mode ON (Right-click to disable)"}'
    exit 0
fi

WS_JSON=$(hyprctl activeworkspace -j 2>/dev/null)
WS_ID=$(echo "$WS_JSON" | grep -oP '"id"\s*:\s*\K-?\d+' | head -n1)
STATE_FILE="$HOME/.config/hypr/modules/workspace_layouts.lua"

WS_LAYOUT=""
if [ -n "$WS_ID" ] && [ -f "$STATE_FILE" ]; then
    WS_LAYOUT=$(python3 -c 'import re,sys; m=re.search(rf"workspace\s*=\s*\"{sys.argv[2]}\",\s*(?:tiled_)?layout\s*=\s*\"([^\"]+)\"", open(sys.argv[1]).read()); print(m.group(1) if m else "")' "$STATE_FILE" "$WS_ID")
fi
[ -z "$WS_LAYOUT" ] && WS_LAYOUT=$(echo "$WS_JSON" | grep -oP '"tiledLayout"\s*:\s*"\K[^"]+' | head -n1)
[ -z "$WS_LAYOUT" ] && WS_LAYOUT=$(grep -oP '(?:tiled_)?layout\s*=\s*"\K[^"]+' ~/.config/hypr/modules/layout.lua 2>/dev/null | head -n1)

LABEL="${WS_LAYOUT#lua:}"
LABEL="${LABEL:-dwindle}"

echo "{\"text\": \"   ${LABEL^^}\", \"class\": \"${LABEL}\", \"tooltip\": \"Workspace ${WS_ID} Layout: ${LABEL^^} (Left-click: cycle | Right-click: Game Mode)\"}"
