import os, shutil
from PIL import Image, ImageSequence

assets_dir = os.path.expanduser("~/.local/share/lock-assets")
anim_dir = "/tmp/lock-anim"
shutil.rmtree(anim_dir, ignore_errors=True)
os.makedirs(anim_dir, exist_ok=True)

def extract_webp(name, src_file, fw, fh, top_bias=0.28):
    out_sub = os.path.join(anim_dir, name)
    os.makedirs(out_sub, exist_ok=True)
    if not os.path.exists(src_file):
        return 0
    im = Image.open(src_file)
    idx = 0
    for frame in ImageSequence.Iterator(im):
        fr = frame.convert("RGB")
        scale = max(fw / fr.width, fh / fr.height)
        nw, nh = int(fr.width * scale), int(fr.height * scale)
        fr = fr.resize((nw, nh), Image.Resampling.BILINEAR)
        cx = (nw - fw) // 2
        cy = int((nh - fh) * top_bias)
        fr = fr.crop((cx, cy, cx + fw, cy + fh))
        # Bake CRT horizontal scanlines onto each animation frame
        px = fr.load()
        for y in range(0, fh, 3):
            for x in range(fw):
                r, g, b = px[x, y]
                px[x, y] = (int(r * 0.62), int(g * 0.62), int(b * 0.62))
        fr.save(os.path.join(out_sub, f"{idx:04d}.png"), "PNG")
        idx += 1
    if idx > 0:
        shutil.copyfile(os.path.join(out_sub, "0000.png"), os.path.join(anim_dir, f"{name}_cur.png"))
    return idx

g_cnt = extract_webp("girl",  os.path.join(assets_dir, "girl.webp"),  1307, 556, 0.22)
t_cnt = extract_webp("truth", os.path.join(assets_dir, "truth.webp"), 227,  304, 0.35)
s_cnt = extract_webp("skull", os.path.join(assets_dir, "skull.webp"), 227,  304, 0.35)
print(f"Extracted frames -> girl:{g_cnt}, truth:{t_cnt}, skull:{s_cnt}")
