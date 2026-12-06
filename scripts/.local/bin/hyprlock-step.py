#!/usr/bin/env python3
import os, sys, time

name = sys.argv[1]
sub = f"/home/xander/.cache/hyprlock/anim/{name}"
frames = sorted(f for f in os.listdir(sub) if f.endswith(".png")) if os.path.isdir(sub) else []
if frames:
    print(os.path.join(sub, frames[int(time.time()) % len(frames)]))
