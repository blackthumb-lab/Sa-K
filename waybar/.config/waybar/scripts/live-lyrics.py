#!/usr/bin/env python3
import bisect, json, os, pickle, re, subprocess

if os.path.exists("/tmp/hypr-gamemode.on"):
    print('{"text":"","class":"hidden"}')
    raise SystemExit(0)

def get_json(cmd):
    try:
        return json.loads(subprocess.check_output(cmd, text=True, stderr=subprocess.DEVNULL))
    except Exception:
        return None

status = get_json(["rmpc", "status"])
if not status or status.get("state") != "Play":
    print('{"text":"","class":"hidden"}')
    raise SystemExit(0)

song = get_json(["rmpc", "song"])
song_file = song.get("file") if song else None
if not song_file:
    print('{"text":"","class":"hidden"}')
    raise SystemExit(0)

lrc_path = os.path.join(os.path.expanduser("~/Music"), os.path.splitext(song_file)[0] + ".lrc")
if not os.path.exists(lrc_path):
    print('{"text":"","class":"hidden"}')
    raise SystemExit(0)

cache_file = "/dev/shm/waybar-lyrics-cache.pkl"
entries = None
try:
    if os.path.exists(cache_file):
        cached_path, cached_mtime, cached_entries = pickle.load(open(cache_file, "rb"))
        if cached_path == lrc_path and cached_mtime == os.path.getmtime(lrc_path):
            entries = cached_entries
except Exception:
    pass

if entries is None:
    entries = []
    tag_re = re.compile(r"\[(\d+):(\d+(?:\.\d+)?)\]")
    with open(lrc_path, encoding="utf-8", errors="ignore") as f:
        for line in f:
            matches = list(tag_re.finditer(line))
            if not matches:
                continue
            lyric = tag_re.sub("", line).strip()
            for m in matches:
                entries.append((int(m.group(1)) * 60 + float(m.group(2)), lyric))
    entries.sort(key=lambda x: x[0])
    try:
        pickle.dump((lrc_path, os.path.getmtime(lrc_path), entries), open(cache_file, "wb"))
    except Exception:
        pass

if not entries:
    print('{"text":"","class":"hidden"}')
    raise SystemExit(0)

elapsed_obj = status.get("elapsed", {})
elapsed = elapsed_obj.get("secs", 0) + elapsed_obj.get("nanos", 0) / 1e9
idx = bisect.bisect_right([t for t, _ in entries], elapsed + 0.35) - 1

if idx < 0 or not entries[idx][1]:
    print('{"text":"   ♪","class":"instrumental"}')
else:
    text = entries[idx][1]
    print(json.dumps({"text": f"   {text}", "tooltip": text, "class": "active"}, ensure_ascii=False))
