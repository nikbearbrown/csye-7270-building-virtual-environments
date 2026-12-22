# CHECKS-REPORT — claude-liam-walker-survival-shooting-a10-gdd

Master: `exports/landscape/claude-liam-walker-survival-shooting-a10-gdd.mp4`, copied to `<film-output>/claude-liam-walker-survival-shooting-a10-gdd.mp4`.
3840 × 2160, 30 fps, H.264 + AAC 48 kHz stereo, 669.97 s (20,099 frames), 64,379,406 bytes, SHA-256 `aaa14e6d39ed8a4d5254dac82b2cb86b46ac3331928e01008ca5bab8c781e181` (same for both copies).
Shown: game source ea8df69b (course repo), docs and GDD.md at b7b10e38.

| Gate | Result |
|---|---|
| `./art godot-gdd --check` before render | PASS — 21 sections, 20 exact excerpts, 22 evidence files |
| `./art run --height 2160` (third run, after fixes) | exit 0; Gate F present; Gate L clean; Gate SHAPE skip (not finance); Gate V 60 frames, BLOCKER 0, MAJOR 0 |
| `bookend_check.py` | PASS — four bookends correct |
| `factcheck_check.py` | clean — 62 rows, 29 beats covered, 0 uncovered |
| `./art final --height 2160 --fps 30` (Gate T inside) | Gate T PASS (0 FAIL); master written, `status: ready` in `.verified.json` |
| `./art godot-gdd --check` at handoff | PASS — same counts |
| Loudness (ebur128 on master) | −24.6 LUFS integrated, LRA 5.9 LU, true peak −2.8 dBFS (A9 film: −24.51) |

Fixes made because of gates: Gate V MAJOR `underfill` on B07 (dark real subway frame) → media beats declared `sparse_by_design` with a written reason; Gate T FAILs → game stills removed from boards B04/B14/B17 (game text and dark pixels inside board images), two section labels re-set in capitals (old-style figures measured below 41 px), B14 title no longer ends in "for"; B24 card text shortened (was cut with "…").

Frames inspected on the master: B00, B01, B04, B06, B10, B12, B23, BVDT, BHTF, BOUT, gameplay at 192 s and 205 s.
