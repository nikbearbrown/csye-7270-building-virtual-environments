# CHECKS-REPORT — The Little Flame Witch, Played From Launch

Agent-written (Claude Code), 2026-12-12, run 7. What was run on the film, what it returned, what was fixed and what is
still open. Zhefan has not reviewed it or watched the film.

## The film

| | |
|---|---|
| File | `exports/landscape/claude-liam-walker-magic-zhefan-a10-walkthrough.mp4` (media, not in git) |
| Length | 524.733 s (8 min 44.73 s), 15 741 frames at 30 fps |
| Video / audio | H.264 3840×2160; AAC 48 kHz stereo |
| Size | 165 670 609 bytes |
| SHA-256 | `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5` |
| Game source shown | `57df00642` (game folder tree `2cedd9e1…`, identical at `8a47dbc89`; code last changed in `6a37a5646`); build_id `f7f69e50…7492` |
| Beats | 30 (B00–B29): 22 capture beats (three takes), 8 Remotion beats |

## Environment

- Windows 11; Godot 4.7.2-stable `ed1daf0bf` (captures); ffmpeg 9.0.2 (gyan.dev); Python 3.12.7; Node 24.18.0;
  Remotion 4.0.486; faster-whisper 1.2.1 (only for the GDD film).
- Toolkit `E:/7270/brutalist.art` at `29ba0e8` (2026-09-15), not changed. The same two run-time workarounds as A9,
  outside the toolkit: `PYTHONUTF8=1`, and `S/remotion_run.py` mapping `npx` to `npx.cmd`.
- Side effect, undone: every `remotion_scenes.py` run rewrites `runtime/remotion/_bench/consumers.json`; it was
  restored from a backup (sha256 `e0106c34…`) after every run. The toolkit's `git status` afterwards shows only
  `M runtime/remotion/package-lock.json`, modified before this run.

## Checks

**Evidence checker**, `./art godot-waikthrough --check <reel>`: **PASS** before and after the final export. 33
implemented features, 4 planned (pitch items changed or dropped), 34 evidence intervals, 3 captures, each 3840×2160
(session 71.983 s, relaunch 15.333 s, chase 37.600 s). Its own scope line: structural/media evidence only.

**Final export**, `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`: one run, exit 0.
Compiled 30/30 slots (22 capture, 8 graphic), no retime. GATE V: 60 frames sampled, **0 BLOCKER, 0 MAJOR**
(`_qc/REPORT.md`, `_qc/contact_sheet.png`). Gate F found `SHOTLIST.md` (written before the run).

**Independent re-checks of the master** (agent, after the export):

| Check | Result |
|---|---|
| `ffprobe` | 524.733 s; 3840×2160 H.264 30 fps; AAC 48 kHz stereo |
| `ffmpeg -xerror -i … -f null -` | decodes with no error |
| loudness, whole film | mean −26.8 dB, max −1.0 dB |
| B08 game audio (7 s) | mean −19.4 dB, max −1.0 dB: the game's own sound is heard |
| B29 outro, spoken part (3.73 s) | max −10.2 dB: spoken; then the 1.0 s tail at −91 dB (silence) |
| the real save folder after all three takes | 96 files, sha256 list identical to `logs/a10-run7/start/real-userdir-after.txt` |

## The outro: spoken, not silent

prompt-7 asks for the regular outro "with sound this time: A9's outro was silent, a known gap". The installed
`godot-waikthrough` skill says to use an existing stock jingle (`svg/claude/mp3/`), which is not in this checkout
(the same blocker as A9). The toolkit's own upstream history (commit `ecb63431`, present in the local object store
but not checked out) carries `OUTRO-LOCK.md`, which says the claude-liam card is **spoken, never scored** (locked
2026-09-18): Liam reads `"<exact title>. At Nik Bear Brown."`, then a 1.0 s silent hold, `kind: "outro_voice"`, and
"No jingle. No music. No sound effect. Ever." This film follows that lock. The card itself is the regular
`ClaudeTitleOutro` (exact title, `@NikBearBrown`, slug-seeded mascot, no subline). Zhefan has not been asked about
this choice; it is reported here, in `HANDOFF.md` and in the run's report.

## What was fixed during the run

| Found | Fix |
|---|---|
| The first take had no chase: the prompt asks for sight and chase | A third take, `chase`; all three takes re-recorded with the final driver so one driver is the provenance (`CAPTURE.md`) |
| The chase take's driver read the freed player after the scene change (`SCRIPT ERROR`, headless rehearsal) | Read the value recorded earlier (`ok_flags.player_hp`) |
| B12 said the wolf "sees her, closes in": the tick log shows no chase (TELEGRAPH at once, she walked into range) | Narration rewritten from the tick log and revoiced |
| B04 said "two lines" and described one | Both lines named; revoiced |
| B21–B23 ended on 7–12 s held frames | More real time and labelled slow replays from the same frames; holds now 5.1–6.5 s |
| `remotion_scenes.py` skipped two changed cards because their old media existed | Re-rendered with `--only Bxx --force` |
| `CAPTURE.md` said the cursor is not in the frames; the game's aim reticle is | Corrected: the OS cursor is not, the reticle is |

## Agent visual review (not a human check)

Viewed: the contact sheet (60 frames) and full frames at 6:38 (B23), 8:00 (B27) and 8:41.5 (B29). Every gameplay frame
carries its label (SCRIPTED INPUT / LABELLED REPLAY / HELD FRAME, take, frames, rev `57df00642`, APPDATA scratch).
The title's credit line, the pause menu, the tips card, INTERRUPT!, ARMOURED, the end text, the relaunch title's
best time, the F3 leaf and path, and the outro are legible at 1600 px wide. Not judged: whether the film reads well
at normal speed, pacing, and fun or fairness; those are Zhefan's.

## Open

- Not shown in the film (implemented): M / N mute, R after a clear, the pause menu's Restart and Quit, the small
  wolf's growl cancel (`coverage.json`).
- The captures run the project in Godot 4.7.2, not the exported `.exe` (Zhefan played the export).
- Zhefan has not watched the film.

## 2026-12-16 (run 8): published, and watched by Zhefan

Agent-written (Claude Code), from Zhefan's words in run 8's prompt (`HANDOFF.md`, run 8). Not re-rendered.

- **Link** (Google Drive, anyone with the link can view; Zhefan opened it in a private window):
  https://drive.google.com/file/d/1AvSvpwNFQT6uH3NsqBl5T6zf4u44OL7i/view?usp=sharing
- **File:** `claude-liam-walker-magic-zhefan-a10-walkthrough.mp4`, 8:44.7 (524.733 s), 165,670,609 bytes, sha256
  `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5` (re-hashed and probed in run 8: 15,741 frames,
  3840×2160 H.264, 30 fps, AAC 48 kHz stereo).
- "Zhefan has not watched the film" (Open, above) no longer holds: Zhefan watched the final export in full.
