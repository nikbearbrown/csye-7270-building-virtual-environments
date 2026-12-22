# SOURCES — The Little Flame Witch: Why It Is Built This Way

Agent-written (Claude Code), 2026-12-12, run 7. Everything this film shows or quotes, where it came from, and who
made it.

## The document

- `GDD.md` (sha256 `3d2f7649…e0cb` since run 8's second re-bind, below; 297 lines): version 2.0 (2026-11-21), drafted by claude.ai from
  Zhefan's answers and Assignment 4 GDD, every decision Zhefan's (`GDD.md:5`); the Assignment 10 update (from line
  136) added by Claude Code at Zhefan's request, with A10.8b recording Zhefan's own words. Every excerpt on screen is
  copied verbatim by line number (`capture-src/excerpts.json`, `gdd-evidence.json`); the document views are
  **reconstructed reading views** (the toolkit's `GodotDesignBoard`), labelled so on screen.

## The game

- `walker-magic-zhefan` at `57df00642`, build_id `f7f69e504543aad6f51caad64c80d045bed8267965a65347f1d4ab2149167492`
  (film 1's `CAPTURE.md`: sha256 of the sorted manifest of `git archive 57df00642 walker-magic-zhefan`, 662 files).
- Game evidence: film 1's captures, reused unchanged (same bytes, hashes in film 1's `CAPTURE.md:68, 72`):
  `capture/session.mp4` `62ce667d…6938` and `capture/chase.mp4` `91e804ca…6103`, both scripted input through Godot's
  input path, Movie Maker at 60 fps, APPDATA pointed at `E:/7270/scratch-appdata`. Film 1's `CAPTURE.md` and
  `coverage.json` record the takes.

## Records quoted (copied into `evidence/`, hashed)

- Test and audit logs from `logs/a10-run2`, `a10-run3`, `a10-run5`, `a10-run6/export`, `a10-run7/start` (Claude
  Code ran them; `HANDOFF.md`).
- `PLAYTEST-2026-12-12.md`: Zhefan's playtest record, written up by claude.ai from Zhefan's words (committed
  `57df00642`).
- Excerpts of `HANDOFF.md`, `TEST-REPORT.md`, `PERFORMANCE.md`, `FRICTIONAL.md` (Claude Code's records, the five
  capacities as Zhefan's record names them), and `git show -s` for the commits the film names.

## Production

- Narration: Liam, in for Bear, Kokoro `am_onyx` (local), the A9 voice. Word timings: faster-whisper 1.2.1 through the
  toolkit's `runtime/scripts/align.py`, used only to light each card as its phrase is spoken.
- Cards and boards: the Brutalist toolkit's Remotion patterns at `29ba0e8` (`ClaudeComposerAsk`,
  `BrutalistHesitantWriter`, `GodotDesignBoard`, `WalkerGodotSetup`, `ClaudeVerdictArtifact`, `ClaudeTitleOutro`).
- Script, beat sheet, evidence ledger and these records: Claude Code (agent). Zhefan has not reviewed them.
- No commercial game is shown or claimed about. No music; no game audio in this film.

## 2026-12-16 (run 8), agent-written

- `GDD.md`'s hash: the old value `3e98b31b0cc6e6b19ef65d65dd2d65efd8e1df56082a0d26de7ff8f48e975f8c` hashed a working copy
  with mixed line endings from the A9 copy; the new value is
  `3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340`, the LF file with two text fixes outside every
  excerpt (A10.7, A10.8b). The excerpts are unchanged.
- The two captures left `gdd-evidence.json` because film media are not in git (Zhefan's decision); their values stay in
  film 1's `CAPTURE.md`, line 68 (`62ce667d8f4ea9593ba1837a77c6b3f0f50e22dadbeec75f48acfbd9e7c46938`) and line 72
  (`91e804ca44a320978c3d355970d5fabfdef10d1921b2c26c7ed995b8dc556103`). The 30 evidence files are hashed as LF.
  Every old and new value: `CHECKS-REPORT.md`, run 8.
- The film: https://drive.google.com/file/d/1fMRTd4MkZHs4bJi0tluq_VrRnNg5cT71/view?usp=sharing
  (`claude-liam-walker-magic-zhefan-a10-gdd.mp4`, 667.700 s, 85,266,482 bytes, sha256
  `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76`).

- Second re-bind (2026-12-16, run 8, at Zhefan's request): `3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340` → `3d2f76494a9f9012d13fbd9bec9ecd7b1ca103f1cb5c8438acb22c8d76a1e0cb`, after `GDD.md`'s revision-6 status rows
  and D2-D4 were updated to match A10.9's evening update (Zhefan's decision). The excerpts are unchanged.
