#!/usr/bin/env python3
"""Build media/<beat>.mp4 for the film's gameplay beats (agent; A10 copy of the A9 script, labels extended).

  python capture-src/build_media.py <reel> <work dir> [beat ...]

For every beat whose shot.capture lists segments, this picks frames from the hashed captures (capture/<take>.mp4,
60 fps, 3840x2160 = the game's 640x360 canvas scaled x6 nearest-neighbour) and writes a 30 fps 3840x2160 clip of
exactly ceil(actual_duration_s * 30) frames, the beat's render_duration_s, so compile.py neither retimes nor cuts it.

Segments (frame numbers are the capture's, 0-based, 60 fps):
  real  {from, to}          real time: output frame j shows capture frame from + 2j
  slow  {from, to, factor}  labelled replay at 1/factor speed: output frame j shows from + floor(2j / factor)
  hold  {frame[, frames]}   labelled held frame; the last segment of a beat has no "frames" and fills the rest
Every segment carries a burned-on label naming what it is: SCRIPTED INPUT / LABELLED REPLAY / HELD FRAME, the take,
the frames, the revision, the canvas scaling, whether the game's audio is heard (a segment with "audio": "game"), and
that APPDATA points at the scratch folder. Nothing in the game's pixels is changed.

The captures are decoded once to 640x360 with a nearest-neighbour downscale. That is exact up to the capture's own
x264 quantisation: each 6x6 block of a x6 nearest-neighbour image is one colour, and 4:2:0 chroma blocks (2x2) never
straddle two 6x6 blocks. Writes capture-src/media-plan.json: every beat's segments with their output frame ranges.
"""
import json, math, shutil, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

FPS = 30
REV = "57df00642"
W, H = 3840, 2160
FONT = "C:/Windows/Fonts/segoeui.ttf"
FONT_B = "C:/Windows/Fonts/segoeuib.ttf"
KIND = {"real": ("SCRIPTED INPUT · REAL TIME", (233, 150, 120)),
        "slow": ("LABELLED REPLAY · 1/{factor} SPEED", (240, 200, 90)),
        "hold": ("HELD FRAME", (140, 200, 240))}


def sh(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"command failed: {' '.join(map(str, cmd))}\n{r.stderr[-1500:]}")
    return r.stdout


def frames_of(reel, work, take):
    d = work / "frames" / take
    src = reel / "capture" / f"{take}.mp4"
    stamp = d / ".source"
    if not stamp.exists() or stamp.read_text() != str(src.stat().st_size):
        shutil.rmtree(d, ignore_errors=True)
        d.mkdir(parents=True)
        sh(["ffmpeg", "-v", "error", "-i", src, "-vf", "scale=640:360:flags=neighbor", "-start_number", "0",
            str(d / "%06d.png")])
        stamp.write_text(str(src.stat().st_size))
    return d, len(list(d.glob("*.png")))


def label(seg, path):
    title, accent = KIND[seg["kind"]]
    title = title.format(factor=seg.get("factor", 1))
    if seg["kind"] == "hold":
        line2 = f"take {seg['take']} · capture frame {seg['frame']} (60 fps) · rev {REV}"
    else:
        line2 = f"take {seg['take']} · capture frames {seg['from']}–{seg['to'] - 1} (60 fps) · rev {REV}"
    sound = "GAME AUDIO ON" if seg.get("audio") == "game" else "game audio muted"
    line3 = f"game canvas 640×360, ×6 nearest-neighbour · {sound}"
    line4 = "APPDATA → scratch folder · Zhefan's real save untouched"
    f1, f2, f3 = ImageFont.truetype(FONT_B, 58), ImageFont.truetype(FONT, 42), ImageFont.truetype(FONT, 38)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rows = [(title, f1, accent), (line2, f2, (240, 240, 240)), (line3, f3, (200, 200, 200)),
            (line4, f3, (200, 200, 200))]
    widths = [d.textbbox((0, 0), t, font=f)[2] for t, f, _ in rows]
    pad, gap = 40, 14
    heights = [d.textbbox((0, 0), t, font=f)[3] for t, f, _ in rows]
    bw, bh = max(widths) + 2 * pad, sum(heights) + gap * 2 + 2 * pad
    x1, y0 = 3600, 160
    x0 = x1 - bw
    d.rounded_rectangle([x0, y0, x1, y0 + bh], radius=22, fill=(12, 14, 20, 205), outline=accent + (255,), width=4)
    y = y0 + pad
    for (t, f, c), h in zip(rows, heights):
        d.text((x0 + pad, y), t, font=f, fill=c + (255,))
        y += h + gap
    img.save(path)


def pick(seg, n):
    if seg["kind"] == "hold":
        return [seg["frame"]] * n
    a, b = seg["from"], seg["to"]
    k = seg.get("factor", 1)
    return [min(a + (2 * j) // k, b - 1) for j in range(n)]


def seg_len(seg):
    if seg["kind"] == "hold":
        return seg.get("frames")
    return math.ceil((seg["to"] - seg["from"]) * seg.get("factor", 1) / 2)


def main():
    reel, work = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    only = set(sys.argv[3:])
    sheet = json.loads((reel / "beat_sheet.json").read_text(encoding="utf-8"))
    plan_path = reel / "capture-src" / "media-plan.json"
    plan = json.loads(plan_path.read_text(encoding="utf-8")) if plan_path.exists() else {}
    for beat in sheet["beats"]:
        segs = ((beat.get("shot") or {}).get("capture") or {}).get("segments")
        bid = beat["beat_id"]
        if not segs or (only and bid not in only):
            continue
        total = math.ceil(float(beat["actual_duration_s"]) * FPS - 1e-8)
        fixed = [seg_len(s) for s in segs[:-1]]
        last = seg_len(segs[-1])
        if last is not None:
            sys.exit(f"{bid}: the last segment must be a flexible hold")
        rest = total - sum(fixed)
        if rest < 15:
            sys.exit(f"{bid}: narration {beat['actual_duration_s']} s leaves {rest} frames for the final hold; "
                     "pad the narration or shorten a segment")
        lengths = fixed + [rest]
        seq = work / "seq" / bid
        shutil.rmtree(seq, ignore_errors=True)
        seq.mkdir(parents=True)
        labels, rec, j = [], [], 0
        for i, (seg, n) in enumerate(zip(segs, lengths)):
            src, count = frames_of(reel, work, seg["take"])
            chosen = pick(seg, n)
            if max(chosen) >= count:
                sys.exit(f"{bid}: segment {i} asks for frame {max(chosen)}; {seg['take']} has {count}")
            for f in chosen:
                shutil.copyfile(src / f"{f:06d}.png", seq / f"{j:06d}.png")
                j += 1
            lp = seq / f"label{i}.png"
            label(seg, lp)
            labels.append((lp, j - n, j - 1))
            rec.append(dict(seg, out_frames=[j - n, j - 1], out_s=[round((j - n) / FPS, 4), round(j / FPS, 4)]))
        inputs = ["-framerate", str(FPS), "-start_number", "0", "-i", str(seq / "%06d.png")]
        chain, prev = [f"[0:v]scale={W}:{H}:flags=neighbor[g0]"], "g0"
        for i, (lp, a, b) in enumerate(labels):
            inputs += ["-i", str(lp)]
            chain.append(f"[{prev}][{i + 1}:v]overlay=0:0:enable='between(n,{a},{b})'[g{i + 1}]")
            prev = f"g{i + 1}"
        chain.append(f"[{prev}]format=yuv420p[out]")
        out = reel / "media" / f"{bid}.mp4"
        out.parent.mkdir(exist_ok=True)
        sh(["ffmpeg", "-v", "error", "-y"] + inputs + ["-filter_complex", ";".join(chain), "-map", "[out]",
            "-frames:v", str(total), "-c:v", "libx264", "-preset", "medium", "-crf", "12", "-r", str(FPS),
            "-an", str(out)])
        got = int(sh(["ffprobe", "-v", "error", "-count_frames", "-select_streams", "v:0", "-show_entries",
                      "stream=nb_read_frames", "-of", "csv=p=0", str(out)]).strip())
        if got != total:
            sys.exit(f"{bid}: wrote {got} frames, wanted {total}")
        plan[bid] = {"frames": total, "duration_s": total / FPS, "narration_s": beat["actual_duration_s"],
                     "segments": rec}
        print(f"{bid}: {total} frames ({total / FPS:.3f} s) from {len(segs)} segments")
    plan_path.write_text(json.dumps(plan, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
