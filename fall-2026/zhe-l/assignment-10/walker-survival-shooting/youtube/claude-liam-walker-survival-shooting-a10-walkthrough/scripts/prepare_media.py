#!/usr/bin/env python3
"""prepare_media.py — media/<BID>.mp4 for every gameplay beat, at native 3840 x 2160, 30 fps.

Real Movie Maker PNG frames of the scripted-input takes, one whole contiguous segment per beat (segs.py), never retimed.
A black disclosure strip is burned in along the bottom. If the narration runs past the segment, the last real frame is
held with "held final frame" on screen. Each clip has exactly round(actual_duration_s * 30) frames.
Run after finish_audio.py: python -I scripts/prepare_media.py [BID ...]
"""
import json
import math
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REEL / "scripts"))
from segs import CAP, resolve  # noqa: E402

FONT = r"<brutalist.art>/runtime/fonts/Lato/static/Lato-Bold.ttf"
F64 = ImageFont.truetype(FONT, 60)
F56 = ImageFont.truetype(FONT, 56)
W, H, FPS = 3840, 2160, 30
STRIP = 150
SEG = resolve()


def box(d, xy, text, font, pad=22):
    x, y = xy
    tw = d.textlength(text, font=font)
    d.rectangle([x - pad, y - pad + 4, x + tw + pad, y + font.size + pad], fill=(0, 0, 0))
    d.text((x, y), text, font=font, fill=(255, 255, 255))


def game_frame(take, n, text, top=None):
    im = Image.open(CAP / take / f"frame{n:08d}.png").convert("RGB")
    d = ImageDraw.Draw(im)
    d.rectangle([0, H - STRIP, W, H], fill=(0, 0, 0))
    d.text((80, H - STRIP + 42), text, font=F64, fill=(255, 255, 255))
    lab = f"frame {n}"
    d.text((W - 80 - d.textlength(lab, font=F64), H - STRIP + 42), lab, font=F64, fill=(200, 200, 200))
    if top:
        box(d, (W - 80 - d.textlength(top, font=F56), 1500), top, F56)
    return im


def encode(folder, out, count):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(FPS), "-i", str(folder / "m%05d.png"),
                    "-frames:v", str(count), "-c:v", "libx264", "-preset", "medium", "-crf", "14", "-pix_fmt", "yuv420p",
                    "-r", str(FPS), str(out)], check=True)


def build(bid, beat):
    need = math.ceil(float(beat["actual_duration_s"]) * FPS - 1e-8)
    take, a, b, text = SEG[bid]
    out = REEL / "media" / f"{bid}.mp4"
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        k = 0
        for n in range(a, b + 1):
            if k >= need:
                break
            game_frame(take, n, text).save(tmp / f"m{k:05d}.png", compress_level=1)
            k += 1
        real = k
        if k < need:
            held = game_frame(take, a + k - 1, text, "held final frame")
            while k < need:
                held.save(tmp / f"m{k:05d}.png", compress_level=1)
                k += 1
        encode(tmp, out, need)
    return {"frames": need, "take": take, "first": a, "last": a + real - 1, "real": real, "held": need - real}


sheet = {b["beat_id"]: b for b in json.load(open(REEL / "beat_sheet.json", encoding="utf-8"))["beats"]}
todo = sys.argv[1:] or list(SEG)
rp = REEL / "media" / "prepare_media.json"
report = json.load(open(rp)) if rp.exists() else {}
for bid in todo:
    report[bid] = build(bid, sheet[bid])
    print(bid, report[bid], flush=True)
    json.dump(report, open(rp, "w"), indent=1)
