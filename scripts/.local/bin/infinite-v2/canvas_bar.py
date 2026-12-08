#!/usr/bin/env python3
import json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hypr_ipc import hyprctl_json

ws = hyprctl_json(["activeworkspace"]) or {}
ws_id = str(ws.get("id", 1))
clients = [c for c in (hyprctl_json(["clients"]) or []) if str(c.get("workspace", {}).get("id")) == ws_id]
floating = [c for c in clients if c.get("floating")]

scale = 1.0
try:
    st = json.load(open("/tmp/infinite-canvas-zoom.json"))
    scale = st.get(ws_id, {}).get("scale", 1.0)
except Exception:
    pass

mode_icon = "  " if floating else "  "
text = f"{mode_icon} {scale:.2f}x [{len(floating)}/{len(clients)}]"
tooltip = (
    f"Infinite Canvas (WS {ws_id})\n"
    f"Zoom: {scale:.2f}x | Floating: {len(floating)} / {len(clients)}\n"
    f"Left-Click: Reset Zoom (1.00x)\n"
    f"Right-Click: Toggle Infinite Floating Canvas\n"
    f"Scroll: Zoom Canvas In / Out"
)
print(json.dumps({"text": text, "tooltip": tooltip, "class": "zoomed" if abs(scale - 1.0) > 0.01 else "normal"}))
