#!/usr/bin/env python3
"""finish_audio.py — after generate_audio_kokoro.py: fix every beat's clock. Idempotent (works from the raw mp3s).

- B01 (hesitant writer): 0.8 s of silence before the voice. BOUT: 1.0 s silent tail (OUTRO-LOCK).
- Gameplay beats: the clock is max(real segment, narration); a shorter narration is padded with silence, so the action
  is never cut or slowed. A longer narration holds the segment's last real frame (labelled "held final frame").
- The take's own sound (Movie Maker frame.wav) is mixed under Liam at GAME_GAIN for the segment's real frames.
- Every padded beat gets a WAV of exact length and actual_duration_s = frames / 30 (compile ratio 1.000000).
Run: python -I scripts/finish_audio.py
"""
import json
import math
import subprocess
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REEL / "scripts"))
from segs import CAP, resolve  # noqa: E402

FPS = 30
GAME_GAIN = 0.18  # about -15 dB: the game's own sounds (tablet, footsteps, gunshots) stay under Liam
SEG = resolve()


def dur(p):
    return float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                          "-of", "default=nw=1:nk=1", str(p)]))


def make_wav(src, out, lead, total, game=None):
    af = []
    if lead:
        ms = int(lead * 1000)
        af.append(f"adelay={ms}|{ms}")
    af.append(f"apad=whole_dur={total:.6f}")
    if game is None:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(src), "-af", ",".join(af), "-t", f"{total:.6f}",
                        "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le", str(out)], check=True)
        return
    wav, a, b = game
    fc = (f"[0:a]aresample=48000,aformat=channel_layouts=stereo,{','.join(af)}[n];"
          f"[1:a]atrim=start={a / FPS:.6f}:end={(b + 1) / FPS:.6f},asetpts=PTS-STARTPTS,aresample=48000,"
          f"aformat=channel_layouts=stereo,volume={GAME_GAIN},apad=whole_dur={total:.6f}[g];"
          f"[n][g]amix=inputs=2:duration=longest:normalize=0[m]")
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
    game = None
    if bid in SEG:
        t, s, e, _ = SEG[bid]
        need = max(need, e - s + 1)
        game = (CAP / t / "frame.wav", s, e)
    if game or lead or tail or need > math.ceil(a * FPS - 1e-8):
        out = REEL / "mp3" / f"beat-{bid}-clock.wav"
        make_wav(raw, out, lead, need / FPS, game)
        b["audio_file"] = f"mp3/beat-{bid}-clock.wav"
    else:
        b["audio_file"] = f"mp3/beat-{bid}.mp3"
    b["voice_s"] = round(a, 3)
    b["actual_duration_s"] = need / FPS
    b.pop("render_duration_s", None)
    rem = b.get("shot", {}).get("remotion")
    if rem:
        rem.setdefault("props", {})["durationSeconds"] = need / FPS
    total += need / FPS
(REEL / "beat_sheet.json").write_text(json.dumps(sheet, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
print(f"Runtime: {total:.2f} s ({total / 60:.2f} min)")
for b in sheet["beats"]:
    seg = SEG.get(b["beat_id"])
    real = (seg[2] - seg[1] + 1) / FPS if seg else 0
    print(b["beat_id"], "voice", round(b["voice_s"], 2), "clock", round(b["actual_duration_s"], 2), "real", round(real, 2),
          "HOLD" if seg and b["voice_s"] > real else "")
