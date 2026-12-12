"""A10 run 4 (prompt-4 step 9): contrast of the mage and the great wolf against what is behind them, from the capture
harness's frames (tests/capture_backdrop.gd, mode "shots"): <prefix>.png (everything), <prefix>_no_player.png and
<prefix>_no_wolf.png (the same paused frame with one sprite hidden).

For each sprite: its pixels are where the full frame differs from the frame without it; "behind" is the hidden frame's
pixels under that mask (the cave the sprite covers). The sprites are unshaded 2D art, so each palette colour is exact.
Reported, as WCAG contrast ratios (relative luminance from sRGB, (L1 + 0.05) / (L2 + 0.05)):
  - robe: the mage's brown pixels (coat, boots, staff: red above blue, not bright) against what is behind them;
  - mean: the sprite's mean colour against the mean colour behind it.
The great wolf's mask is split at x = <wolf_split> (screen px): its body to the right (facing left), its telegraph
line to the left (only when the frame shows a telegraph).
Assignment 7 measured robe-to-cave 3.07 in level 1 (TUNING.md, 2026-11-12) but did not record its pixel method; these
numbers are not comparable to it. Run on level 1's frame (mode "level1") for a baseline measured the same way.

From assignment-10/:  python walker-magic-zhefan/tools/measure_contrast.py screenshots/boss_telegraph_gold [wolf_split]
A10 run 5: each sprite is measured only if its hidden frame exists, and <prefix>_no_fireball.png adds the fireball
(the in-flight frame "boss_fireball" of mode "shots").
"""
import os
import sys
from collections import Counter

from PIL import Image


def lin(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def lum(rgb):
    r, g, b = rgb[:3]
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


def ratio(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def mean(px):
    n = len(px)
    return tuple(round(sum(p[i] for p in px) / n) for i in range(3))


def brown(c):
    r, g, b = c
    return r > b + 8 and g >= b - 4 and lum(c) < 0.2


## A10 run 5: --mask-from=<prefix> takes each sprite's pixel mask from another capture of the same tick (the before
## frames), so a before/after comparison measures the same pixels: a bluer background otherwise lets more of a
## sprite's dark outline pass the 24-level difference and pulls the sprite's mean down.
MASK_FROM = None


def measure(full, hidden, name, keep=lambda x: True):
    a = full.load()
    b = hidden.load()
    w, h = full.size
    src_a, src_b = a, b
    if MASK_FROM is not None:
        suffix = {"fireball": "_no_fireball", "mage": "_no_player"}.get(name, "_no_wolf")
        src_a = Image.open(MASK_FROM + ".png").convert("RGB").load()
        src_b = Image.open(MASK_FROM + suffix + ".png").convert("RGB").load()
    mask = [(x, y) for y in range(h) for x in range(w)
            if keep(x) and sum(abs(src_a[x, y][i] - src_b[x, y][i]) for i in range(3)) > 24]
    if not mask:
        return {"sprite": name, "pixels": 0}
    sprite = [a[x, y][:3] for x, y in mask]
    behind = [b[x, y][:3] for x, y in mask]
    bg = mean(behind)
    xs = [p[0] for p in mask]
    ys = [p[1] for p in mask]
    out = {"sprite": name, "pixels": len(mask), "bbox": (min(xs), min(ys), max(xs), max(ys)),
           "top_colours": Counter(sprite).most_common(3), "sprite_mean": mean(sprite), "behind_mean": bg,
           "mean_to_behind": round(ratio(mean(sprite), bg), 2)}
    robe = [(a[x, y][:3], b[x, y][:3]) for x, y in mask if brown(a[x, y][:3])]
    if name == "mage" and robe:
        rm, rb = mean([p[0] for p in robe]), mean([p[1] for p in robe])
        out.update({"robe_pixels": len(robe), "robe_mean": rm, "behind_robe": rb, "robe_to_behind": round(ratio(rm, rb), 2)})
    return out


def main(prefix, split=None):
    full = Image.open(prefix + ".png").convert("RGB")
    if os.path.exists(prefix + "_no_fireball.png"):
        print("CONTRAST %s" % measure(full, Image.open(prefix + "_no_fireball.png").convert("RGB"), "fireball"))
    if not os.path.exists(prefix + "_no_player.png"):
        return
    print("CONTRAST %s" % measure(full, Image.open(prefix + "_no_player.png").convert("RGB"), "mage"))
    wolf = Image.open(prefix + "_no_wolf.png").convert("RGB")
    if split is None:
        print("CONTRAST %s" % measure(full, wolf, "wolf"))
    else:
        print("CONTRAST %s" % measure(full, wolf, "wolf body", lambda x: x >= split))
        print("CONTRAST %s" % measure(full, wolf, "wolf telegraph line", lambda x: x < split))


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--mask-from=")]
    for a in sys.argv[1:]:
        if a.startswith("--mask-from="):
            MASK_FROM = a.split("=", 1)[1]
    main(args[0], int(args[1]) if len(args) > 1 else None)
