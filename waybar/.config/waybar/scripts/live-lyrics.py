#!/usr/bin/env python3
import bisect, json, os, re, socket, sys, time

OFFSET = 0.0  # Increase (+0.2) if lyrics feel late; decrease (-0.2) if early

def mpd_query():
    try:
        s = socket.create_connection(("127.0.0.1", 6600), timeout=0.5)
        f = s.makefile("r", encoding="utf-8", errors="ignore")
        f.readline()  # OK MPD banner
        s.sendall(b"command_list_begin\nstatus\ncurrentsong\ncommand_list_end\n")
        info = {}
        for line in f:
            line = line.rstrip("\n")
            if line == "OK":
                break
            if ": " in line:
                k, v = line.split(": ", 1)
                info[k] = v
        s.close()
        return info
    except Exception:
        return None

def load_lrc(path):
    entries = []
    tag_re = re.compile(r"\[(\d+):(\d+(?:\.\d+)?)\]")
    with open(path, encoding="utf-8", errors="ignore") as f:
        for line in f:
            matches = list(tag_re.finditer(line))
            if not matches:
                continue
            lyric = tag_re.sub("", line).strip()
            for m in matches:
                entries.append((int(m.group(1)) * 60 + float(m.group(2)), lyric))
    entries.sort(key=lambda x: x[0])
    return entries

last_out = None
cached_lrc = None
cached_mtime = 0
cached_entries = []
music_dir = os.path.expanduser("~/Music")

def emit(obj):
    global last_out
    out = json.dumps(obj, ensure_ascii=False)
    if out != last_out:
        print(out, flush=True)
        last_out = out

while True:
    if os.path.exists("/tmp/hypr-gamemode.on"):
        emit({"text": "", "class": "hidden"})
        time.sleep(0.5)
        continue

    info = mpd_query()
    if not info or info.get("state") != "play" or "file" not in info:
        emit({"text": "", "class": "hidden"})
        time.sleep(0.3)
        continue

    lrc_path = os.path.join(music_dir, os.path.splitext(info["file"])[0] + ".lrc")
    if not os.path.exists(lrc_path):
        emit({"text": "", "class": "hidden"})
        time.sleep(0.4)
        continue

    try:
        mtime = os.path.getmtime(lrc_path)
        if lrc_path != cached_lrc or mtime != cached_mtime:
            cached_entries = load_lrc(lrc_path)
            cached_lrc = lrc_path
            cached_mtime = mtime
    except Exception:
        emit({"text": "", "class": "hidden"})
        time.sleep(0.4)
        continue

    if not cached_entries:
        emit({"text": "", "class": "hidden"})
        time.sleep(0.4)
        continue

    elapsed = float(info.get("elapsed", 0.0)) + OFFSET
    idx = bisect.bisect_right([t for t, _ in cached_entries], elapsed) - 1

    if idx < 0 or not cached_entries[idx][1]:
        emit({"text": "♪", "class": "instrumental"})
    else:
        text = cached_entries[idx][1]
        emit({"text": text, "tooltip": text, "class": "active"})

    time.sleep(0.15)
