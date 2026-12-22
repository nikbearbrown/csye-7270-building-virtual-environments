#!/usr/bin/env python3
"""finish_audio.py — after generate_audio_kokoro.py: fix every beat's clock and resolve card cues. Idempotent.

- B01: 0.8 s lead silence. BOUT: 1.0 s silent tail (OUTRO-LOCK).
- Gameplay beats: clock = max(sum of real ranges, narration); the take's own sound mixed under Liam at 0.18.
- Every padded beat gets a WAV of exact length; actual_duration_s = frames / 30; Remotion durationSeconds = the same.
- Board cues: each cue phrase is placed at (word index of the phrase / word count) x voice length.
Run: python -I scripts/finish_audio.py
"""
import json
import math
import re
import subprocess
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REEL / "scripts"))
from media_plan import PLAY, CAP  # noqa: E402

FPS = 30
GAME_GAIN = 0.18


def dur(p):
    return float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                          "-of", "default=nw=1:nk=1", str(p)]))


def words(s):
    return [t.strip(".") for t in re.findall(r"[\w'.-]+", s.lower()) if t.strip(".")]


def cue_at(text, phrase, total):
    w, p = words(text), words(phrase)
    for i in range(len(w) - len(p) + 1):
        if w[i:i + len(p)] == p:
            return round(max(0.0, i / len(w) * total - 0.3), 2)
    raise SystemExit(f"cue phrase not found: {phrase!r}")


def make_wav(src, out, lead, total, ranges=None):
    af = []
    if lead:
        ms = int(lead * 1000)
        af.append(f"adelay={ms}|{ms}")
    af.append(f"apad=whole_dur={total:.6f}")
    if not ranges:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(src), "-af", ",".join(af), "-t", f"{total:.6f}",
                        "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le", str(out)], check=True)
        return
    take = ranges[0][0]
    wav = CAP / take / "frame.wav"
    parts, labels = [], []
    for k, (_, a, b) in enumerate(ranges):
        parts.append(f"[1:a]atrim=start={a / FPS:.6f}:end={(b + 1) / FPS:.6f},asetpts=PTS-STARTPTS,aresample=48000,"
                     f"aformat=channel_layouts=stereo[p{k}]")
        labels.append(f"[p{k}]")
    fc = (f"[0:a]aresample=48000,aformat=channel_layouts=stereo,{','.join(af)}[n];" + ";".join(parts) + ";" +
          "".join(labels) + f"concat=n={len(ranges)}:v=0:a=1,volume={GAME_GAIN},apad=whole_dur={total:.6f}[g];"
          "[n][g]amix=inputs=2:duration=longest:normalize=0[m]")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(src), "-i", str(wav), "-filter_complex", fc, "-map", "[m]",
                    "-t", f"{total:.6f}", "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le", str(out)], check=True)


sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))
total = 0.0
for b in sheet["beats"]:
    bid = b["beat_id"]
    raw = REEL / "mp3" / f"beat-{bid}.mp3"
    a = dur(raw)
    lead = 0.8 if bid == "B01" else 0.0
    tail = 1.0 if bid == "BOUT" else 0.0
    need = math.ceil((a + lead + tail) * FPS - 1e-8)
    ranges = PLAY.get(bid)
    if ranges:
        need = max(need, sum(e - s + 1 for _, s, e in ranges))
    if ranges or lead or tail or need > math.ceil(a * FPS - 1e-8):
        out = REEL / "mp3" / f"beat-{bid}-clock.wav"
        make_wav(raw, out, lead, need / FPS, ranges)
        b["audio_file"] = f"mp3/beat-{bid}-clock.wav"
    else:
        b["audio_file"] = f"mp3/beat-{bid}.mp3"
    b["voice_s"] = round(a, 3)
    b["actual_duration_s"] = need / FPS
    rem = b.get("shot", {}).get("remotion")
    if rem:
        props = rem.setdefault("props", {})
        props["durationSeconds"] = need / FPS
        if b.get("cue_phrases"):
            props["cues"] = [{"at": cue_at(b["narration_text"], ph, a), "card": i} for i, ph in enumerate(b["cue_phrases"])]
            ats = [c["at"] for c in props["cues"]]
            assert ats == sorted(ats), (bid, ats)  # noqa
            b["shot"]["show"] = [{"at": "0.05", "event": "excerpt and status in"}] + [
                {"at": f"{c['at']:.2f}", "event": f"card {c['card'] + 1} lights ('{ph}')"} for c, ph in zip(props["cues"], b["cue_phrases"])]
    total += need / FPS
(REEL / "beat_sheet.json").write_text(json.dumps(sheet, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
print(f"Runtime: {total:.2f} s ({total / 60:.2f} min)")
for b in sheet["beats"]:
    print(b["beat_id"], round(b["voice_s"], 2), round(b["actual_duration_s"], 3))
