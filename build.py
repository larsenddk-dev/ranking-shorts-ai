#!/usr/bin/env python3
"""Build a vertical ranking video from clips.json.

Usage:  python build.py [clips.json]
Needs:  Python 3, Pillow, ffmpeg on PATH.

For each clip it draws a title band and a numbered list on the left, with each
rank label appearing as soon as its clip starts, then joins everything into one mp4.
Clip audio is dropped. Add voice, captions, sounds or effects by asking Claude to extend this file.
"""
import json, os, subprocess, sys, tempfile
from PIL import Image, ImageDraw, ImageFont

W, H, FPS = 1080, 1920, 30
BAND = 300

def font(size):
    for p in ("C:/Windows/Fonts/arialbd.ttf",
              "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def overlay(cfg, shown, path):
    """shown: {rank: label} revealed so far."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, BAND], fill=(0, 0, 0, 255))
    top, bottom = cfg["title"]
    accent = tuple(cfg.get("accent", [60, 230, 110]))
    f = font(92)
    for text, y, col in ((top, 60, (255, 255, 255)), (bottom, 170, accent)):
        w = d.textlength(text, font=f)
        d.text(((W - w) / 2, y), text, font=f, fill=col)
    n = cfg["slots"]
    step = 130
    y0 = BAND + 60
    for rank in range(1, n + 1):
        y = y0 + (rank - 1) * step
        d.text((40, y), f"{rank}.", font=font(80), fill=(255, 255, 255), stroke_width=4, stroke_fill=(0, 0, 0))
        if rank in shown:
            d.text((150, y + 14), shown[rank], font=font(52), fill=accent, stroke_width=4, stroke_fill=(0, 0, 0))
    im.save(path)

def run(cmd):
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def main():
    cfg_path = sys.argv[1] if len(sys.argv) > 1 else "clips.json"
    cfg = json.load(open(cfg_path, encoding="utf8"))
    out = cfg.get("output", "video.mp4")
    tmp = tempfile.mkdtemp()
    shown, segs = {}, []
    for i, c in enumerate(cfg["clips"]):
        shown[c["rank"]] = c["label"]
        ov = os.path.join(tmp, f"ov{i}.png")
        overlay(cfg, shown, ov)
        seg = os.path.join(tmp, f"seg{i}.mp4")
        vf = (f"[0:v]scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},fps={FPS}[v];"
              f"[v][1:v]overlay=0:0,format=yuv420p")
        run(["ffmpeg", "-y", "-ss", str(c.get("start", 0)), "-t", str(c["length"]), "-i", c["file"],
             "-i", ov, "-filter_complex", vf, "-an", "-c:v", "libx264", "-crf", "20", seg])
        segs.append(seg)
    lst = os.path.join(tmp, "list.txt")
    with open(lst, "w") as fh:
        for s in segs:
            fh.write("file '" + s.replace("\\", "/") + "'\n")
    run(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", lst, "-c", "copy", out])
    print("wrote", out)

if __name__ == "__main__":
    main()
