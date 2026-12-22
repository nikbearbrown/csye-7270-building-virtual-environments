#!/usr/bin/env python3
"""prepare_media.py — media/<BID>.mp4 for the gameplay and terminal beats, native 3840 x 2160, 30 fps.

Gameplay: the take's real Movie Maker PNG frames, ranges from media_plan.py, never retimed; a black disclosure strip
names the take and frame range. When the narration runs past the footage, the last real frame is held and labelled
"held final frame". Terminal: the document image above the strip. Exactly need frames per clip.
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
from media_plan import PLAY, DOCS, CAP, REV  # noqa: E402

FONT = r"<brutalist.art>/runtime/fonts/Lato/static/Lato-Bold.ttf"
F64, F56 = ImageFont.truetype(FONT, 64), ImageFont.truetype(FONT, 56)
W, H, FPS, STRIP = 3840, 2160, 30, 150


def strip(im, text, top=None):
    d = ImageDraw.Draw(im)
    d.rectangle([0, H - STRIP, W, H], fill=(0, 0, 0))
    d.text((80, H - STRIP + 40), text, font=F64, fill=(255, 255, 255))
    if top:
        tw = d.textlength(top, font=F56)
        x, y = W - 80 - tw, 1500
        d.rectangle([x - 22, y - 18, x + tw + 22, y + 56 + 22], fill=(0, 0, 0))
        d.text((x, y), top, font=F56, fill=(255, 255, 255))
    return im


def encode(folder, out, count):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(FPS), "-i", str(folder / "m%05d.png"),
                    "-frames:v", str(count), "-c:v", "libx264", "-preset", "medium", "-crf", "14", "-pix_fmt", "yuv420p",
                    "-r", str(FPS), str(out)], check=True)


def build(bid, beat):
    need = math.ceil(float(beat["actual_duration_s"]) * FPS - 1e-8)
    out = REEL / "media" / f"{bid}.mp4"
    rep = {"frames": need}
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        k = 0
        if bid in PLAY:
            last = None
            used = []
            for take, a, b in PLAY[bid]:
                text = f"SCRIPTED INPUT · NOT A PLAYTEST · {REV} · take {take} · frames {a}–{b}"
                for n in range(a, b + 1):
                    if k >= need:
                        break
                    last = (take, n, text)
                    strip(Image.open(CAP / take / f"frame{n:08d}.png").convert("RGB"), text).save(tmp / f"m{k:05d}.png", compress_level=1)
                    k += 1
                used.append([take, a, b])
            rep.update(ranges=used, real=k, held=need - k)
            if k < need:
                take, n, text = last
                held = strip(Image.open(CAP / take / f"frame{n:08d}.png").convert("RGB"), text, "held final frame")
                while k < need:
                    held.save(tmp / f"m{k:05d}.png", compress_level=1)
                    k += 1
        else:
            png, text = DOCS[bid]
            src = Image.open(REEL / "docs" / f"{png}.png").convert("RGB")
            im = Image.new("RGB", (W, H), (0, 0, 0))
            im.paste(src, (0, 0))
            im = strip(im, text)
            for _ in range(need):
                im.save(tmp / f"m{k:05d}.png", compress_level=1)
                k += 1
            rep.update(doc=png)
        encode(tmp, out, need)
    return rep


(REEL / "media").mkdir(exist_ok=True)
sheet = {b["beat_id"]: b for b in json.load(open(REEL / "beat_sheet.json", encoding="utf-8"))["beats"]}
todo = sys.argv[1:] or list(PLAY) + list(DOCS)
rp = REEL / "media" / "prepare_media.json"
report = json.load(open(rp)) if rp.exists() else {}
for bid in todo:
    report[bid] = build(bid, sheet[bid])
    print(bid, report[bid], flush=True)
    json.dump(report, open(rp, "w"), indent=1)
