#!/usr/bin/env python3
import json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hypr_ipc import hyprctl_json

ws = hyprctl_json(["activeworkspace"]) or {}
ws_id = str(ws.get("id", 1))
clients = [c for c in (hyprctl_json(["clients"]) or []) if str(c.get("workspace", {}).get("id")) == ws_id]
floating = [c for c in clients if c.get("floating")]

pan_x, pan_y = 0.0, 0.0
try:
    st = json.load(open("/tmp/infinite-canvas-gpu.json"))
    pan_x = st.get("panX", 0.0)
    pan_y = st.get("panY", 0.0)
except Exception:
    pass

mode_icon = "  " if floating else "  "
text = f"{mode_icon} [{len(floating)}/{len(clients)}]"
tooltip = (
    f"Infinite Canvas (WS {ws_id}) | Pan: ({pan_x:.0f}, {pan_y:.0f})\n"
    f"Super + Alt + Mouse: Pan 2D Canvas\n"
    f"Super + Tab: Gather / Restore Windows\n"
    f"Right-Click: Toggle Floating Canvas (Super+Shift+D)"
)
print(json.dumps({"text": text, "tooltip": tooltip, "class": "normal"}))
