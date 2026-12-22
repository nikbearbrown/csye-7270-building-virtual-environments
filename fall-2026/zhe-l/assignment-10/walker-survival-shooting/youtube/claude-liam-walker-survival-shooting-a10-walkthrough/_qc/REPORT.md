# Gate V — visual QC report

Frames sampled: 54  ·  BLOCKER: 0  ·  MAJOR: 0

Regional text-contrast checks (all declared regions required): B02, B03, B04, B05, B06, B07, B08, B09, B10, B11, B12, B13, B14, B15, B16, B17, B18, B19, B20, B21, B22, B23. Whole-frame dimming/scene color is not text contrast; empty-frame, fill and declared safe-area checks remain active. Visual content review remains required.

Clean — no BLOCKER/MAJOR defects. ✓
## Manual review of the master (Claude Code, 2026-12-21)
Master: `exports/landscape/claude-liam-walker-survival-shooting-a10-walkthrough.mp4`, 3840 × 2160, 30 fps, 443.47 s, SHA-256 `58966d3bcfe2ca374c30713ae41f97b5d4857bd5c00ce1b2ce8969ce6adbf4bb` (matches `.verified.json`).

- Frames looked at (1/4 scale): 15 s (B00 composer, disclosure lines), 45 s (B01 "the tablet is a computer."), 60 s (B02 start screen), 110 s (B06 Discovered, F3), 125 s (B07 red rays), 182/190/200 s (B12 Unlock failed, B13 capture, analyzer with cycles #1/#2 and bars), 236 s (B16 desk), 252 s (B17 furniture behind the start screen), 300 s (B20 crate open), 330 s (B21 file menu with Rename), 350 s (B23 lights off), 395 s (Verdict), 430 s (Your Turn), 442 s (outro title, @NikBearBrown). Every gameplay frame carries the "SCRIPTED INPUT · ea8df69b · take …" strip and its frame number. No blank, black or slate frames seen.
- Listen check (volumedetect): mean −27.2 dB (B00), −27.6 dB (B06 drone gunfire), −27.2 dB (B12), −29.3 dB (B23), −27.1 dB (Verdict), −25.9 dB (outro); max ≤ −3.0 dB. Integrated −24.4 LUFS, true peak −3.0 dBFS, LRA 7.8 LU. Game audio sits under the narration in every gameplay beat; the last 1.2 s peaks at −51.2 dB (silent tail).
- Known on-screen issues, all real game behaviour and named in the film: floating "Screw" labels over the tablet (B09); F3 text overlapping the tablet window title (B12–B13); light dust specks not visible (B23, not claimed).
