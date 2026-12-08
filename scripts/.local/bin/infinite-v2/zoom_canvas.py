#!/usr/bin/env python3
import json, os, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hypr_ipc import hyprctl_json, move_window_exact_lua, resize_window_exact_lua, toggle_floating_lua, batch, batch_async

mode = sys.argv[1] if len(sys.argv) > 1 else "in"
state_file = "/tmp/infinite-canvas-zoom.json"

ws = hyprctl_json(["activeworkspace"])
if not ws:
    sys.exit(0)
ws_id = ws.get("id")

monitors = hyprctl_json(["monitors"]) or []
mon = next((m for m in monitors if m.get("name") == ws.get("monitor")), None)
cx = (mon["width"] / 2.0) if mon else 960.0
cy = (mon["height"] / 2.0) if mon else 540.0

all_clients = [
    c for c in (hyprctl_json(["clients"]) or [])
    if c.get("workspace", {}).get("id") == ws_id
]
if not all_clients:
    sys.exit(0)

# Auto-float tiled windows when zooming so Infinite Canvas works immediately without needing Super+Shift+D first
tiled = [c for c in all_clients if not c.get("floating")]
if tiled and mode in ("in", "out"):
    batch([toggle_floating_lua(c["address"]) for c in tiled], timeout=3)
    all_clients = [
        c for c in (hyprctl_json(["clients"]) or [])
        if c.get("workspace", {}).get("id") == ws_id and c.get("floating")
    ]

clients = [c for c in all_clients if c.get("floating")]
if not clients:
    sys.exit(0)

state = {}
if os.path.exists(state_file):
    try:
        state = json.load(open(state_file))
    except Exception:
        state = {}

ws_key = str(ws_id)
cur_scale = state.get(ws_key, {}).get("scale", 1.0)
orig_map = state.get(ws_key, {}).get("windows", {})

for c in clients:
    addr = c["address"]
    if abs(cur_scale - 1.0) < 0.01 or addr not in orig_map:
        orig_map[addr] = {
            "x": c["at"][0],
            "y": c["at"][1],
            "w": c["size"][0],
            "h": c["size"][1],
        }
    else:
        orig_map[addr]["x"] = cx + (c["at"][0] - cx) / cur_scale
        orig_map[addr]["y"] = cy + (c["at"][1] - cy) / cur_scale

if mode == "in":
    new_scale = min(2.0, round(cur_scale * 1.15, 3))
elif mode == "out":
    new_scale = max(0.25, round(cur_scale / 1.15, 3))
else:
    new_scale = 1.0

if abs(new_scale - 1.0) < 0.06:
    new_scale = 1.0

# If zooming > 1.0x, use Hyprland's native GPU shader camera zoom (cursor:zoom_factor) for crisp magnification!
# If zooming <= 1.0x (bird's-eye overview), reset GPU zoom to 1.0 and scale the 2D window canvas smoothly!
if new_scale > 1.0:
    subprocess.Popen(["hyprctl", "keyword", "cursor:zoom_factor", str(new_scale)],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    exprs = []
    for c in clients:
        addr = c["address"]
        o = orig_map[addr]
        exprs.append(resize_window_exact_lua(o["w"], o["h"], addr))
        exprs.append(move_window_exact_lua(o["x"], o["y"], addr))
    if exprs:
        batch_async(exprs)
else:
    subprocess.Popen(["hyprctl", "keyword", "cursor:zoom_factor", "1.0"],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    exprs = []
    for c in clients:
        addr = c["address"]
        o = orig_map[addr]
        nw = max(140, int(round(o["w"] * new_scale)))
        nh = max(95, int(round(o["h"] * new_scale)))
        nx = int(round(cx + (o["x"] - cx) * new_scale))
        ny = int(round(cy + (o["y"] - cy) * new_scale))
        exprs.append(resize_window_exact_lua(nw, nh, addr))
        exprs.append(move_window_exact_lua(nx, ny, addr))
    if exprs:
        batch_async(exprs)

if abs(new_scale - 1.0) < 0.01:
    state.pop(ws_key, None)
else:
    state[ws_key] = {"scale": new_scale, "windows": orig_map}

json.dump(state, open(state_file, "w"))
