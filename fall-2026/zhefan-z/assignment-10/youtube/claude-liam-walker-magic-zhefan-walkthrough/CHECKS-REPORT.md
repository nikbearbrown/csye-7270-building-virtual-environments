# CHECKS-REPORT — A Behaviour Tree for the Great Wolf

Agent-written (Claude Code), 2026-12-09. What was run on the film, what it returned, what was fixed and what is
still open. Zhefan has not reviewed it.

## The film

| | |
|---|---|
| File | `exports/landscape/claude-liam-walker-magic-zhefan-walkthrough.mp4` (media, not in git) |
| Length | 623.467 s (10 min 23.47 s), 18 704 frames at 30 fps |
| Video / audio | H.264 3840×2160; AAC 48 kHz stereo |
| Size | 46 210 924 bytes |
| SHA-256 | `852346b5b842d17d16505c01881235a607db8ec0adc2fdf8c948da260c70a93f` |
| Game source shown | `35bd9807` (the game tree is identical at `e07a93c3`, its last change) |
| Beats | 36 (B00–B35): 14 capture beats, 22 Remotion beats |

## Environment

- Windows 11; Godot 4.7.2-stable (captures); ffmpeg 9.0.2 (gyan.dev); Python 3.12.7; Node 24.18.0; Remotion 4.0.486.
- Toolkit `E:/7270/brutalist.art` at `29ba0e8`, which was not changed. Two run-time workarounds were needed, both
  outside the toolkit:
  - `PYTHONUTF8=1`, because the toolkit reads files with the default encoding, which is GBK here;
  - a scratch wrapper that maps `npx` to `npx.cmd` for `remotion_scenes.py`.
- Side effect, undone: each `remotion_scenes.py` run rewrites the toolkit's
  `runtime/remotion/_bench/consumers.json`, and a backup was restored after every run. Afterwards the toolkit's
  `git status` shows only `M runtime/remotion/package-lock.json`, which was already modified before this session.

## The two checks prompt-9 names

**Evidence checker**, `./art godot-waikthrough --check <reel>`:

- **PASS**, before and after the final export.
- Counts: 11 implemented features, 2 planned (run cycle, far-side balance), 17 evidence intervals, 4 captures
  (3840×2160).
- Its own scope line: structural/media evidence only; visual truth, inventory completeness and final-film QC still
  need review (below).

**Final export and its render-integrity gate**, `./art final <reel> --height 2160 --fps 30`:

| Run | Result | Fix |
|---|---|---|
| 1 | REFUSED at gate F: no `SHOTLIST.md` | Wrote `SCRIPT.md` and `SHOTLIST.md` from the beat sheet |
| 2 | Compiled 36/36, no retime or center-cut. GATE V: 0 BLOCKER, 34 MAJOR. 28 were low-contrast (0.08–0.17 < 0.3) on the 14 capture beats; 6 were underfill (31%, 31%, 44% < 55%) on B05, B29 and B32 | Each capture beat declares its text region, the segment label at [0.66, 0.085, 0.93, 0.185], with a reason, so contrast is measured there, not on the whole dark game frame. B05, B29 and B32 were redrawn as two-column comparisons and re-rendered |
| 3 | PASS: 72 frames sampled, 0 BLOCKER, 0 MAJOR; duration, `-xerror` decode and audibility pass | — |
| 4 | PASS, the same: 0 BLOCKER, 0 MAJOR; duration 623.467 s; decode clean | Re-export after a label typo found by eye in run 3: B32's right card read "Ai", now "AI" |

The regional contrast check does not exempt anything else: empty-frame, fill and safe-area checks still run on the
capture beats. `qc.full_bleed: true` exempts only the edge check, because the game canvas fills the frame on purpose.

## Looked at, not only probed

- The `_qc/contact_sheet.png` of run 3 (16 frames) and ten frames of the final at 172, 244, 290, 430, 455, 488,
  548, 580, 604 and 620 s.
- Every gameplay frame carries its segment label and `rev 35bd9807`: "SCRIPTED INPUT · REAL TIME", "LABELLED REPLAY ·
  1/n SPEED" or "HELD FRAME". The debug leaf text, the range circle and the red/green ray are readable at 4K.
- Earlier passes viewed the four takes' contact sheets, sampled frames of every gameplay clip and the Remotion beats'
  contact sheets.
- Audio per beat, in the final (`volumedetect` over each beat's slot):
  - B00–B34 average −26.6 to −27.3 dB, peaks −2.9 to −8.5 dB;
  - every slot is within 0.03 s of its measured narration;
  - B35 (outro) is −91 dB, silent.

## Open or not checked

- **Outro jingle: asset blocker.** The godot-walkthrough skill and `OUTRO-LOCK.md` ask for the existing slug-seeded
  jingle from `svg/claude/mp3/`. That folder is not in this toolkit checkout (`svg/` does not exist), and
  `ClaudeTitleOutro` has no audio of its own, so the 7 s outro card is silent. The skill says to report missing stock
  outro assets rather than invent a substitute, so no jingle was added.
- **Lip-sync of words to gameplay** was planned per segment, not checked frame by frame across all 10 minutes.
- **Readability and fun at normal speed** are Zhefan's call. The film shows the real-time takes, but this report does
  not judge them.
- **Coverage scope**: the film is not a complete walkthrough. `coverage.json` says so, and lists the run cycle and
  the far-side balance as planned.
- **The tree's cost** after the chase and the armour was not re-measured (`TEST-REPORT.md:247`; the cost runs are from `fb91e367`). The film says so on
  B29 and in the verdict.
