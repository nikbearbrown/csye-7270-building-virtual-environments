# BUILD-PROMPT — how to rebuild this film

Agent-written (Claude Code), 2026-12-12, run 7. This film was built from Zhefan's prompt-7 Part B, item 4
(`PROMPTS.md`), with the Brutalist toolkit at `E:/7270/brutalist.art` (`29ba0e8`, not changed):
`skills/make/godot-gdd/SKILL.md` with the walker modifier, its `references/design-evidence.md` and
`scripts/verify_gdd.py`, and the ai-explainer chassis. Free and local only: Kokoro `am_onyx`, faster-whisper,
Remotion, ffmpeg. No paid API, no upload, no push.

Paths: `REEL` = this folder; `TK` = `E:/7270/brutalist.art`; `A` = the assignment-10 folder; `S` = a scratch folder
outside both repositories. Every toolkit Python call needs `PYTHONUTF8=1`. The generator scripts in `capture-src/`
are copies of the scratch scripts that made this film (their paths are absolute to this machine).

1. **Game evidence**: copy film 1's `capture/session.mp4` and `capture/chase.mp4` into `REEL/capture/` (same bytes;
   film 1's `CAPTURE.md` says how they were recorded).
2. **Beat sheet**: `python capture-src/make_sheet2.py REEL A/GDD.md`. It reads each excerpt from `GDD.md` by line
   number (`capture-src/excerpts.json`), keeps the audio fields of unchanged beats, and, once `mp3/words.json`
   exists, lights each board card at the first aligned word of its phrase.
3. **Evidence ledger**: `python capture-src/build_evidence2.py` copies the small records into `evidence/` and writes
   `gdd-evidence.json` (GDD hash, section coverage, excerpts, evidence hashes).
4. **Check before rendering**: `cd TK && PYTHONUTF8=1 ./art godot-gdd --check REEL --gdd A/GDD.md`.
5. **Narration**: `cd TK && PYTHONUTF8=1 python runtime/scripts/generate_audio_kokoro.py REEL`, then
   `PYTHONUTF8=1 python runtime/scripts/align.py REEL` (word timings), then step 2 again (word-timed cues), then
   `python capture-src/mix_audio.py REEL` (pads capture beats; the outro's 1.0 s tail).
6. **Gameplay beats**: `python capture-src/build_media.py REEL S/bm2` (B08, B10, B15, labelled).
7. **Remotion beats**: `cd TK && PYTHONUTF8=1 python capture-src/remotion_run.py REEL` (maps `npx` to `npx.cmd`; runs
   `runtime/scripts/remotion_scenes.py` unchanged); restore `TK/runtime/remotion/_bench/consumers.json` afterwards.
7b. **Board inset**: `python capture-src/inset_boards.py REEL S/boards-orig` scales every `GodotDesignBoard` beat to
   97.5% on its own background, so the component's fixed `@NikBearBrown` handle sits inside title-safe (GATE V's
   edge-bleed; `CHECKS-REPORT.md`). Keeps the component's render in `S/boards-orig/`; after re-rendering a board, delete
   its kept copy first.
8. **Records**: `capture-src/make_records.py` (SCRIPT.md, SHOTLIST.md), `capture-src/make_prompts.py` (PROMPTS.md);
   FACTCHECK, GDD-COVERAGE, SOURCES, RIFF, CHECKS-REPORT by hand.
9. **Final**: `cd TK && PYTHONUTF8=1 ./art final REEL --height 2160 --fps 30 --out REEL/exports/landscape`.
10. **Check again** (step 4) at handoff; look at the contact sheet and full frames (`CHECKS-REPORT.md`).

Rules kept: exact excerpts only; reconstructed reading views and proposed diagrams labelled; game evidence labelled
as scripted input, replay or held frame; a design status on every body beat; machine evidence kept apart from
Zhefan's judgements, which are quoted only from committed records; the Walker opening (illustrative reconstruction),
summary, Verdict (the five capacities exactly as `FRICTIONAL.md` has them), Your Turn (one hypothesis, one test), and
the regular outro, spoken per the upstream OUTRO-LOCK (film 1's `CHECKS-REPORT.md`); no captions; media and audio out
of git.
