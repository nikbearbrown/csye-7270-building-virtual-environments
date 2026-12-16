#!/usr/bin/env python3
"""Finish the film's beat audio after Kokoro, before build_media.py (agent, A10).

  python capture-src/mix_audio.py <reel>

Kokoro writes mp3/beat-Bxx.mp3 (Liam's narration) and actual_duration_s. Three beat kinds need more, and this script
does only that, from the narration file Kokoro wrote (kept as mp3/beat-Bxx.voice.mp3, so a rerun starts from it):

  1. A capture beat whose fixed segments need more time than the narration: trailing silence is added, so the action
     is never retimed (the compositor holds a beat for its audio's length).
  2. The beat with "game_audio": {"take", "from", "to"} (capture frames, 60 fps): the first segment is a hold sized to
     the narration plus 0.4 s; then the real-time segment plays with the game's own sound, cut from capture/<take>.wav
     (Movie Maker's recording, frame n = n/60 s) at exactly its frames; 0.5 s of silence ends it. No narration over it.
  3. The outro ("outro_tail_s"): the spoken title and handle, then that many seconds of silence on the card
     (upstream OUTRO-LOCK, brutalist.art ecb6343, locked 2026-09-18: the card is spoken, never scored).

actual_duration_s is set to the finished file's measured length. Nothing in the game's pixels or sound is altered.
"""
import hashlib, json, math, shutil, subprocess, sys
from pathlib import Path

FPS = 30


def sh(cmd):
    r = subprocess.run([str(c) for c in cmd], capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"command failed: {' '.join(map(str, cmd))}\n{r.stderr[-1500:]}")
    return r.stdout


def digest(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def length(p):
    return float(sh(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p]).strip())


def seg_frames(seg):
    if seg["kind"] == "hold":
        return seg.get("frames")
    return math.ceil((seg["to"] - seg["from"]) * seg.get("factor", 1) / 2)


def main():
    reel = Path(sys.argv[1]).resolve()
    sheet_path = reel / "beat_sheet.json"
    sheet = json.loads(sheet_path.read_text(encoding="utf-8"))
    for b in sheet["beats"]:
        bid = b["beat_id"]
        mp3 = reel / "mp3" / f"beat-{bid}.mp3"
        voice = reel / "mp3" / f"beat-{bid}.voice.mp3"
        segs = ((b.get("shot") or {}).get("capture") or {}).get("segments")
        ga, tail = b.get("game_audio"), b.get("outro_tail_s")
        if not (segs or tail) or not mp3.exists():
            continue
        if not voice.exists() or digest(mp3) != b.get("audio_mixed_sha256"):
            shutil.copyfile(mp3, voice)          # Kokoro wrote this narration: keep it as the source
        narr = length(voice)
        tmp = reel / "mp3" / f"beat-{bid}.tmp.mp3"
        if tail:
            sh(["ffmpeg", "-v", "error", "-y", "-i", voice, "-af", f"apad=pad_dur={tail}", "-c:a", "libmp3lame",
                "-b:a", "192k", tmp])
            note = f"spoken outro {narr:.2f} s + {tail} s silent hold"
        elif ga:
            hold = math.ceil((narr + 0.4) * FPS)
            segs[0] = {"kind": "hold", "take": ga["take"], "frame": ga["from"], "frames": hold}
            real = ga["to"] - ga["from"]
            a0, dur = ga["from"] / 60, real / 60
            sh(["ffmpeg", "-v", "error", "-y", "-i", voice, "-ss", f"{a0:.6f}", "-t", f"{dur:.6f}",
                "-i", reel / "capture" / f"{ga['take']}.wav", "-filter_complex",
                f"[0:a]aresample=48000,aformat=channel_layouts=stereo,apad=whole_dur={hold / FPS:.6f}[v];"
                f"[1:a]aresample=48000,aformat=channel_layouts=stereo[g];"
                f"[v][g]concat=n=2:v=0:a=1,apad=pad_dur=0.5[out]", "-map", "[out]", "-c:a", "libmp3lame",
                "-b:a", "192k", tmp])
            note = (f"narration {narr:.2f} s over a {hold}-frame hold, then the game's own sound for capture frames "
                    f"{ga['from']}-{ga['to'] - 1}, then 0.5 s silence")
        else:
            need = sum(seg_frames(s) for s in segs[:-1]) + 15
            if need <= math.floor(narr * FPS):
                if b.get("audio_note"):
                    b.pop("audio_note")
                b["actual_duration_s"] = round(narr, 3)
                shutil.copyfile(voice, mp3)
                b["audio_mixed_sha256"] = digest(mp3)
                continue
            sh(["ffmpeg", "-v", "error", "-y", "-i", voice, "-af", f"apad=whole_dur={need / FPS + 0.05:.6f}",
                "-c:a", "libmp3lame", "-b:a", "192k", tmp])
            note = f"narration {narr:.2f} s + trailing silence so the action plays at its own speed"
        tmp.replace(mp3)
        b["actual_duration_s"] = round(length(mp3), 3)
        b["audio_note"] = note
        b["audio_mixed_sha256"] = digest(mp3)
        print(f"{bid}: {note} -> {b['actual_duration_s']} s")
    sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
