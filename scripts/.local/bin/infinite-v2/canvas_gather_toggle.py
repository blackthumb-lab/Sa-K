#!/usr/bin/env python3
import fcntl
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hypr_ipc import (
    batch,
    hyprctl_json,
    move_window_exact_lua,
    resize_window_exact_lua,
    toggle_floating_lua,
)

LOCK_FILE = "/tmp/infinite_canvas_gather.lock"
STATE_FILE = "/tmp/infinite_canvas_gather.json"
MEMORY_FILE = os.path.expanduser("~/.cache/infinite_canvas_memory.json")

def get_active_workspace():
    ws = hyprctl_json(["activeworkspace"])
    return ws["id"] if ws else None

def move_to_workspace_lua(addr, ws_id):
    return f'hl.dsp.window.move({{ window = "address:{addr}", workspace = {int(ws_id)} }})'

def load_json(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {}

def save_json(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)

def gather_all_to_canvas(active_ws):
    clients = hyprctl_json(["clients"]) or []
    windows = [
        w for w in clients
        if w.get("mapped") and w.get("workspace", {}).get("id", -1) > 0
    ]
    if not windows:
        return

    windows.sort(key=lambda w: (w["workspace"]["id"], w["at"][0], w["at"][1]))

    saved = {}
    for w in windows:
        saved[w["address"]] = {
            "ws": w["workspace"]["id"],
            "floating": bool(w.get("floating", False)),
            "x": w["at"][0],
            "y": w["at"][1],
            "w": w["size"][0],
            "h": w["size"][1],
        }
    save_json(STATE_FILE, saved)

    prep_exprs = []
    moved_any = False
    for w in windows:
        addr = w["address"]
        if w["workspace"]["id"] != active_ws:
            prep_exprs.append(move_to_workspace_lua(addr, active_ws))
            moved_any = True
        if not w.get("floating"):
            prep_exprs.append(toggle_floating_lua(addr))
    if moved_any:
        prep_exprs.append(f'hl.dsp.focus({{ workspace = {int(active_ws)} }})')
    if prep_exprs:
        batch(prep_exprs, timeout=5)

    # Restore remembered canvas positions/sizes first, and place any brand-new windows cleanly
    mem = load_json(MEMORY_FILE)
    by_addr = mem.get("by_addr", {})
    by_sig = mem.get("by_sig", {})

    remembered = {}
    new_windows = []
    max_right = 120

    for w in windows:
        addr = w["address"]
        sig = f'{w.get("class", "")}::{w.get("title", "")}'
        pos = by_addr.get(addr) or by_sig.get(sig)
        if pos and pos.get("w", 0) > 50 and pos.get("h", 0) > 50:
            remembered[addr] = pos
            max_right = max(max_right, int(pos["x"]) + int(pos["w"]) + 140)
        else:
            new_windows.append(w)

    layout_exprs = []
    for addr, pos in remembered.items():
        layout_exprs.append(resize_window_exact_lua(pos["w"], pos["h"], addr))
        layout_exprs.append(move_window_exact_lua(pos["x"], pos["y"], addr))

    if new_windows:
        cols = max(1, math.ceil(math.sqrt(len(new_windows))))
        card_w, card_h = 1120, 720
        gap_x, gap_y = 140, 120
        start_x = max_right if remembered else 120
        start_y = 90

        for idx, w in enumerate(new_windows):
            addr = w["address"]
            col = idx % cols
            row = idx // cols
            x = start_x + col * (card_w + gap_x)
            y = start_y + row * (card_h + gap_y)
            layout_exprs.append(resize_window_exact_lua(card_w, card_h, addr))
            layout_exprs.append(move_window_exact_lua(x, y, addr))

    if layout_exprs:
        batch(layout_exprs, timeout=5)

def restore_from_canvas():
    saved = load_json(STATE_FILE)
    if not saved:
        if os.path.exists(STATE_FILE):
            os.remove(STATE_FILE)
        return

    active_ws = get_active_workspace()
    clients = hyprctl_json(["clients"]) or []
    by_addr = {w["address"]: w for w in clients}

    # Snapshot current canvas positions & sizes before returning windows to workspaces
    mem = load_json(MEMORY_FILE)
    mem_addr = mem.setdefault("by_addr", {})
    mem_sig = mem.setdefault("by_sig", {})

    for addr in saved:
        w = by_addr.get(addr)
        if not w:
            continue
        pos = {
            "x": w["at"][0],
            "y": w["at"][1],
            "w": w["size"][0],
            "h": w["size"][1],
        }
        mem_addr[addr] = pos
        sig = f'{w.get("class", "")}::{w.get("title", "")}'
        mem_sig[sig] = pos

    save_json(MEMORY_FILE, mem)

    restore_exprs = []
    moved_any = False
    for addr, orig in saved.items():
        w = by_addr.get(addr)
        if not w:
            continue
        if bool(w.get("floating", False)) != orig["floating"]:
            restore_exprs.append(toggle_floating_lua(addr))
        if orig["floating"]:
            restore_exprs.append(resize_window_exact_lua(orig["w"], orig["h"], addr))
            restore_exprs.append(move_window_exact_lua(orig["x"], orig["y"], addr))
        if w.get("workspace", {}).get("id") != orig["ws"]:
            restore_exprs.append(move_to_workspace_lua(addr, orig["ws"]))
            moved_any = True

    if moved_any and active_ws is not None:
        restore_exprs.append(f'hl.dsp.focus({{ workspace = {int(active_ws)} }})')

    if restore_exprs:
        batch(restore_exprs, timeout=5)

    if os.path.exists(STATE_FILE):
        os.remove(STATE_FILE)

def main():
    lock_fd = open(LOCK_FILE, "w")
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        sys.exit(0)

    try:
        if os.path.exists(STATE_FILE):
            restore_from_canvas()
        else:
            ws = get_active_workspace()
            if ws is not None:
                gather_all_to_canvas(ws)
    finally:
        fcntl.flock(lock_fd, fcntl.LOCK_UN)
        lock_fd.close()

if __name__ == "__main__":
    main()
