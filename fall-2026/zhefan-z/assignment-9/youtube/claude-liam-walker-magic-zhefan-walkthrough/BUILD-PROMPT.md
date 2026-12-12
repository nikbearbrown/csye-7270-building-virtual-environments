# BUILD-PROMPT — how to rebuild this film

Agent-written (Claude Code), 2026-12-09. This film was built from Zhefan's prompt-9 Part B (`PROMPTS.md`), with the
Brutalist toolkit at `E:/7270/brutalist.art`: `skills/make/godot-waikthrough/SKILL.md` in walker mode, its
`references/capture-and-coverage.md`, and the ai-explainer chassis. It is all free and local: Godot Movie Maker,
Kokoro `am_onyx`, Remotion, ffmpeg. There is no paid API, no upload and no push.

Paths: `REEL` = this folder; `TK` = `E:/7270/brutalist.art`. On this Windows machine every toolkit Python call needs
`PYTHONUTF8=1` (the toolkit reads files with the default encoding, which is GBK here). `remotion_scenes.py` calls
`npx`, which Windows only has as `npx.cmd`. A scratch wrapper outside both repositories mapped one to the other,
without changing the toolkit.

1. **Capture** (needs a desktop session; moves the OS cursor during casts):
   `git archive HEAD walker-magic-zhefan | tar -x -C <scratch>`, then
   `bash REEL/capture-src/capture.sh <scratch>/walker-magic-zhefan <work dir>`. Each take must print
   `TAKE <take>: OK`.
2. **Narration**: `cd TK && PYTHONUTF8=1 python runtime/scripts/generate_audio_kokoro.py REEL` (writes `mp3/`, and
   `actual_duration_s` into `beat_sheet.json`).
3. **Gameplay beats**: `python REEL/capture-src/build_media.py REEL <work dir>`. It writes `media/B07…B24.mp4` (the
   CAPTURE beats), each exactly `ceil(narration × 30)` frames, and `capture-src/media-plan.json`.
4. **Remotion beats**: `cd TK && PYTHONUTF8=1 python runtime/scripts/remotion_scenes.py REEL` (the other 23 beats,
   rendered at 3840×2160 with `--scale=2`). The toolkit's own pattern index
   (`runtime/remotion/_bench/consumers.json`) was restored afterwards, so the toolkit is unchanged.
5. **Evidence check**: `cd TK && PYTHONUTF8=1 ./art godot-waikthrough --check REEL`.
6. **Final**: `cd TK && PYTHONUTF8=1 ./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape`. This
   includes the render-integrity checks: duration, decode with `-xerror`, audible narration, and GATE V,
   `runtime/qc/final_frame_check.py`, which writes `_qc/REPORT.md` and a contact sheet.
7. **Evidence check again**, then look at the frames: `_qc/` contact sheet and the per-beat samples
   (`CHECKS-REPORT.md`).

Rules kept, from the skill:

- real gameplay only, through the normal input path;
- scripted input labelled as such;
- replays and held frames labelled, outside the real-time action intervals;
- no retiming of gameplay (each clip is pre-trimmed to its exact frame count);
- the regular outro (`ClaudeTitleOutro`, the exact title, `@NikBearBrown`, slug-seeded mascot, silent
  narration). The stock jingle (`svg/claude/mp3/`) is not in this toolkit checkout, so the card is silent: an asset
  blocker, reported in `CHECKS-REPORT.md`, not replaced with a substitute;
- no burned captions;
- media stays out of git (`.gitignore` here).
