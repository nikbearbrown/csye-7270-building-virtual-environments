# BUILD-PROMPT — how to rebuild this film

Agent-written (Claude Code), 2026-12-12, run 7. This film was built from Zhefan's prompt-7 Part B, item 3
(`PROMPTS.md`), with the Brutalist toolkit at `E:/7270/brutalist.art` (`29ba0e8`, not changed):
`skills/make/godot-waikthrough/SKILL.md` in walker mode, its `references/capture-and-coverage.md`, and the
ai-explainer chassis, the way the A9 film was made. Everything is free and local: Godot Movie Maker, Kokoro
`am_onyx`, Remotion, ffmpeg. No paid API, no upload, no push.

Paths: `REEL` = this folder; `TK` = `E:/7270/brutalist.art`; `S` = `E:/7270/scratch-film-a10` (outside both
repositories). Every toolkit Python call needs `PYTHONUTF8=1` (the toolkit reads files with the default encoding, GBK
here). `remotion_scenes.py` calls `npx`, which Windows only has as `npx.cmd`: `capture-src/remotion_run.py` maps one to the
other and runs the toolkit's script unchanged. Each Remotion run rewrites `TK/runtime/remotion/_bench/consumers.json`;
it was restored from a backup after every run.

1. **Isolated copy**: `git archive 57df00642 walker-magic-zhefan | tar -x -C S/copy`; build_id from the archive's
   file manifest (`CAPTURE.md`).
2. **Capture** (needs a desktop session; the driver moves the OS cursor during casts; `APPDATA=E:/7270/scratch-appdata`
   is exported by the script):
   `bash REEL/capture-src/capture.sh S/copy/walker-magic-zhefan S/work session relaunch chase`. Each take must print
   `TAKE <take>: OK`; each was rehearsed headless first.
3. **Beat sheet**: written by `capture-src/make_sheet1.py REEL` (the narration, segments and card props in one place; it keeps
   the audio fields of unchanged beats).
4. **Narration**: `cd TK && PYTHONUTF8=1 python runtime/scripts/generate_audio_kokoro.py REEL [--only …]`, then
   `python REEL/capture-src/mix_audio.py REEL` (pads capture beats; B08's game-audio hold; the outro's 1.0 s tail).
5. **Gameplay beats**: `python REEL/capture-src/build_media.py REEL S/bm` writes `media/B03…B24.mp4`, each exactly
   `ceil(narration × 30)` frames, with the on-screen segment labels, and `capture-src/media-plan.json`.
6. **Remotion beats**: `cd TK && PYTHONUTF8=1 python capture-src/remotion_run.py REEL [--only Bxx --force]`; restore
   `consumers.json`.
7. **Records**: `capture-src/make_records.py` (SCRIPT.md, SHOTLIST.md from the sheet and the media plan), `capture-src/make_prompts.py`
   (PROMPTS.md); FACTCHECK, RIFF, CAPTURE, coverage.json by hand.
8. **Evidence check**: `cd TK && PYTHONUTF8=1 ./art godot-waikthrough --check REEL`.
9. **Final**: `cd TK && PYTHONUTF8=1 ./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape` (gate F,
   compile, duration, `-xerror` decode, audibility, GATE V with `_qc/REPORT.md` and a contact sheet).
10. **Evidence check again**, then look at the contact sheet and sampled frames (`CHECKS-REPORT.md`).

Rules kept, from the skill and the prompt:

- real gameplay only, through the normal input path; scripted input labelled as such on every gameplay segment;
- replays and held frames labelled; no retiming of gameplay (slow segments are labelled replays at whole factors);
- the save folder is a scratch folder, and every gameplay label says so;
- Walker opening (illustrative reconstruction, labelled) and summary; Verdict; Your Turn; the regular outro
  (`ClaudeTitleOutro`, the exact title, `@NikBearBrown`, slug-seeded mascot). The outro is **spoken**, the exact title
  and "At Nik Bear Brown." then a 1.0 s silent hold, following the upstream OUTRO-LOCK; the installed skill's stock
  jingle (`svg/claude/mp3/`) is not in this checkout (`CHECKS-REPORT.md`);
- no burned captions; media and audio stay out of git (`.gitignore`).
