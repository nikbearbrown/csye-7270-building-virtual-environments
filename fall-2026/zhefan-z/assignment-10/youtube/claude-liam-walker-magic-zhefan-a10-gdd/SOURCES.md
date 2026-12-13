# SOURCES — The Little Flame Witch: Why It Is Built This Way

Agent-written (Claude Code), 2026-12-12, run 7. Everything this film shows or quotes, where it came from, and who
made it.

## The document

- `GDD.md` at `57df00642` (sha256 `3e98b31b…5f8c`, 297 lines): version 2.0 (2026-11-21), drafted by claude.ai from
  Zhefan's answers and Assignment 4 GDD, every decision Zhefan's (`GDD.md:5`); the Assignment 10 update (from line
  136) added by Claude Code at Zhefan's request, with A10.8b recording Zhefan's own words. Every excerpt on screen is
  copied verbatim by line number (`capture-src/excerpts.json`, `gdd-evidence.json`); the document views are
  **reconstructed reading views** (the toolkit's `GodotDesignBoard`), labelled so on screen.

## The game

- `walker-magic-zhefan` at `57df00642`, build_id `f7f69e504543aad6f51caad64c80d045bed8267965a65347f1d4ab2149167492`
  (film 1's `CAPTURE.md`: sha256 of the sorted manifest of `git archive 57df00642 walker-magic-zhefan`, 662 files).
- Game evidence: film 1's captures, reused unchanged (same bytes, hashes in `gdd-evidence.json`):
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
