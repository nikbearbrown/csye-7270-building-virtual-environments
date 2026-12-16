#!/usr/bin/env python3
"""Inset every rendered GodotDesignBoard beat by 2.5% on its own background (agent, run 7).

Why: GATE V (runtime/qc/final_frame_check.py) refused the first final with an edge-bleed BLOCKER on every board
beat. Measured on B02 at 1080p: the component's fixed "@NikBearBrown" handle (GodotDesignBoard.tsx:61,
bottom = height*0.04, fontSize 28) reaches row 1035, past the title-safe bottom (1026) plus its margin (7.68).
The component has no prop to move it, and the toolkit is read-only for this run. Scaling the rendered board to
97.5% about the centre, padded with the board's own background colour (sampled from the first frame's top-left
pixel), moves the handle to about row 1023; the gate then measures the real pixels of the frames that ship.
Nothing is declared full_bleed. Originals are kept in E:/7270/scratch-film-a10/boards-orig/.

Usage: python inset_boards.py REEL ORIG_DIR
"""
import json, shutil, subprocess, sys
from pathlib import Path

REEL, ORIG = Path(sys.argv[1]), Path(sys.argv[2])
SCALE = 0.975
W, H = 3840, 2160
w, h = int(W * SCALE), int(H * SCALE)          # 3744 x 2106, both even
x, y = (W - w) // 2, (H - h) // 2              # 48, 27
ORIG.mkdir(parents=True, exist_ok=True)
sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))
boards = [b["beat_id"] for b in sheet["beats"]
          if b["shot"].get("remotion", {}).get("pattern") == "GodotDesignBoard"]
log = []
for bid in boards:
    media = REEL / "media" / f"{bid}.mp4"
    orig = ORIG / f"{bid}.mp4"
    # keep the component's own render once; the inset always starts from it, so a rerun never insets twice.
    # After re-rendering a beat, delete its kept original first.
    if not orig.exists():
        shutil.copy2(media, orig)
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(orig), "-frames:v", "1", "-vf", "format=rgb24,crop=1:1:4:4",
                          "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    colour = "0x%02x%02x%02x" % tuple(raw[:3])
    tmp = media.with_suffix(".inset.mp4")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(orig),
                    "-vf", f"scale={w}:{h}:flags=lanczos,pad={W}:{H}:{x}:{y}:color={colour}",
                    "-c:v", "libx264", "-preset", "medium", "-crf", "14", "-pix_fmt", "yuv420p", "-r", "30",
                    "-c:a", "copy", "-movflags", "+faststart", str(tmp)], check=True)
    tmp.replace(media)
    (ORIG / f"{bid}.inset").write_text(colour + "\n")
    log.append(f"{bid} inset {SCALE} on {colour}")
    print(log[-1], flush=True)
(REEL / "capture-src" / "inset_boards.log").write_text("\n".join(log) + "\n", encoding="utf-8")
