# CHECKS-REPORT — The Little Flame Witch: Why It Is Built This Way

Agent-written (Claude Code), 2026-12-13, run 7. What was run on the film, what it returned, what was fixed and what is
still open. Zhefan has not reviewed it or watched the film.

## The film

| | |
|---|---|
| File | `exports/landscape/claude-liam-walker-magic-zhefan-a10-gdd.mp4` (media, not in git) |
| Length | 664.200 s (11 min 4.2 s), 19 926 frames at 30 fps |
| Video / audio | H.264 3840×2160; AAC 48 kHz stereo |
| Size | 84 817 754 bytes |
| SHA-256 | `d3c48e7cee7e1c85c16cc461f9bf588af7c679ad12423154a5b95c45c9180c00` |
| Game source shown | `57df00642` (game folder tree `2cedd9e1…`, identical at `8a47dbc89`; code last changed in `6a37a5646`); named on B26's card and in every gameplay label |
| Design shown | `GDD.md` 2.0 with its Assignment 10 update, at `57df00642` |
| Beats | 30 (B00–B29): 3 gameplay beats (B08, B10, B15) from film 1's captures, reused byte for byte; 27 Remotion beats, 21 of them `GodotDesignBoard` |

## Environment

The same as film 1 (`../claude-liam-walker-magic-zhefan-a10-walkthrough/CHECKS-REPORT.md`): toolkit
`E:/7270/brutalist.art` at `29ba0e8`, not changed; `PYTHONUTF8=1`; `remotion_run.py` maps `npx` to `npx.cmd`;
`runtime/remotion/_bench/consumers.json` restored from its backup (sha256 `e0106c34…`) after every Remotion run.
faster-whisper 1.2.1 aligned the narration (`capture-src/words.json`), and the board cards light at those word times.

## Checks

**Evidence checker**, `./art godot-gdd --check <reel> --gdd GDD.md`: **PASS** `{"sections": 18, "excerpts": 21,
"evidence_files": 32}`, before rendering, after the records, and after the final export. Its own scope line:
structural coverage only.

**Final export**, `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`:

| Run | Result |
|---|---|
| 1 | **REFUSED** (exit 2) at GATE V: 60 frames, **42 BLOCKER, 2 MAJOR**. Every BLOCKER is `edge-bleed` at the bottom, on the 21 board beats (their 50% and 85% samples). Both MAJORs are `low-contrast` on B12 (0.25 and 0.30 < 0.30) |
| 2 | exit 0, 30/30 slots compiled; GATE V 60 frames, **0 BLOCKER, 0 MAJOR** (`_qc/REPORT.md`, `_qc/contact_sheet.png`) |

**Independent re-checks of the master** (agent, after run 2):

| Check | Result |
|---|---|
| `ffprobe` | 664.200 s; 3840×2160 H.264 30 fps, 19 926 frames; AAC 48 kHz stereo |
| `ffmpeg -xerror -i … -f null -` | decodes with no error |
| loudness, whole film | mean −27.1 dB, max −3.4 dB |
| B08 (gameplay, 18 s) | mean −27.0 dB, max −7.6 dB |
| B29 outro, spoken part (659.0–663.2 s) | max −10.2 dB: spoken; then the 1.0 s tail at −91 dB (silence) |
| Verdict (B27) commits | all 13 hashes are in `FRICTIONAL.md` and are commits in this repository |

## What failed at GATE V, and what was done

**Edge-bleed on every board.** Measured on B02 at 1080p: the lowest ink is the component's own `@NikBearBrown`
handle (`runtime/remotion/src/patterns/GodotDesignBoard.tsx:61`, `bottom: height*0.04`, `fontSize: 28`), which
reaches row 1035. The gate allows the title-safe bottom (1026) plus a margin of 7.68 px, so up to row 1033. The source
line's tail reaches row 1029, which is within bounds. The component has no prop that moves the handle, and the toolkit is
read-only in this run. **Fix:** `capture-src/inset_boards.py` scales each rendered board to 97.5% about its centre, on
its own background colour (`#faf8f4`, sampled from each board's first frame), so the handle's lowest row is 1022. Frame
counts are unchanged (checked on B02, B12 and B25), the audio stream is copied, and the component's renders are kept
in `E:/7270/scratch-film-a10/boards-orig/`. GATE V then measured the frames that ship. **Not used:**
`qc.full_bleed`, which would have declared the boards edge-to-edge artwork and switched the check off for them.
This is a deviation from a plain toolkit render, recorded here, in `BUILD-PROMPT.md` (step 7b) and in `HANDOFF.md`.
The upstream fix belongs to the toolkit's owner: the handle's position in `GodotDesignBoard`.

**B12's contrast, and a card off the frame.** B12 used `layout: "zones"`: four pale tinted zones above the three cards.
The zones pulled the whole-frame contrast down, and the third card ran past the bottom edge, which pushed the
"Reconstructed reading view" label off the frame. **Fix:** B12 uses the `cards` layout like the other boards
(`capture-src/make_sheet2.py`). Its narration, cues and card text are unchanged. It was re-rendered alone
(`--only B12 --force`), and `GDD-COVERAGE.md`'s note now says "drawn as labelled cards".

## What was fixed earlier in the run

| Found | Fix |
|---|---|
| B22 said 22 casts; the audit logs show 22 at all three rates, but 21 at 30 fps on the far side (`FACTCHECK.md`) | "twenty-one or twenty-two casts"; the card says "21–22 casts" |
| B07 gave a reason for the doubled interval without a source | "because in Zhefan's first playtest, holding attack won" (`PLAYTEST-2026-12-12.md:12`) |
| B02 named five labels but the film also uses "dropped" | "Six Labels"; the card reads "Human-checked / pending / dropped" |
| B03's card quoted Zhefan's words in Chinese | The card says "feels good"; the original words are in `FACTCHECK.md` |
| Board cards were not tied to the voice | Each card lights at its phrase's first aligned word (`capture-src/words.json`), 0.1 s early |
| B08, B10 and B15 were short excerpts | Widened with more real-time and labelled replay segments from film 1's takes |

## Agent visual review (not a human check)

Viewed: the contact sheet (16 tiles) and full frames at 5:00 (B12),
9:50 (B26), 10:34 (B27, the Verdict), 10:50 (B28, Your Turn) and 11:03 (B29, the outro). The boards keep their excerpt,
the "Reconstructed reading view" label, the source line and the handle inside the frame. The gameplay tiles carry
their label (HELD FRAME / SCRIPTED INPUT · REAL TIME, take, frames, rev `57df00642`, APPDATA scratch). B26 names
`57df00642`; the Verdict lists the five capacities with the commits `FRICTIONAL.md` gives them. The outro card shows
the exact title and `@NikBearBrown`. Not judged: whether the film reads well at normal speed, pacing, and whether
the argument persuades; those are Zhefan's.

## Open

- The board inset is a workaround for the toolkit component's handle; it has not been raised with the toolkit's owner.
- The outro is spoken per the upstream OUTRO-LOCK, as in film 1; Zhefan has not been asked about it.
- The gameplay evidence is film 1's capture of the project in Godot 4.7.2, not the exported `.exe`.
- Zhefan has not watched the film.

## 2026-12-14: the Verdict's capacity names (supersedes "The film" above)

Zhefan's reviewer (Gemini, reading the film) found wrong capacity names in the Verdict; Claude Code confirmed four.
The agent had expanded the tags itself in run 6 (`85b5972e2`); every gate had passed, because no gate reads meaning.
Fixed at Zhefan's request: PA Plausibility Auditing, PF Problem Formulation, TO Tool Orchestration, IJ Interpretive
Judgment, EI Executive Integration, each tag shown beside its name and spoken ("P A, Plausibility Auditing: …"). TO
gained its commits: `3e549b025` (HANDOFF run 1) to `85b5972e2` (run 6), both checked with `git log` and `git blame`.

| | |
|---|---|
| File | `exports/landscape/claude-liam-walker-magic-zhefan-a10-gdd.mp4` (media, not in git) |
| Length | 667.700 s (11 min 7.7 s), 20 031 frames at 30 fps |
| Size | 85 266 482 bytes |
| SHA-256 | `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76` |
| Verdict (B27) | starts at 10:05.97 (605.966 s, the sum of the compiled clips before it), 35.80 s; B28 at 10:41.77, B29 at 11:02.47 |
| Superseded master | 664.200 s, sha256 `d3c48e7c…0c00` |

What was run, only on B27: Kokoro (`am_onyx`, the same voice) → 35.77 s; `align.py --only B27` (the other 29 beats'
word timings byte-for-byte unchanged); Remotion `--only B27 --force`, with `consumers.json` restored afterwards. B27 is a
`ClaudeVerdictArtifact`, not a `GodotDesignBoard`. It was never inset and has no fixed handle, so it was left as it
was. Its ink stays inside title-safe (rows 194–1009, columns 220–1784 at 1080p).

| Check | Result |
|---|---|
| `./art final` | exit 0; only B27 recompiled; GATE V 60 frames, **0 BLOCKER, 0 MAJOR** |
| `./art godot-gdd --check` | PASS `{"sections": 18, "excerpts": 21, "evidence_files": 32}` |
| `ffmpeg -xerror` | decodes with no error; whole film mean −27.1 dB, max −3.5 dB |
| outro | spoken part max −10.2 dB; 1.0 s tail at −91 dB |
| `words.json` B27 | the five exact terms, each after its spoken tag. `align.py` writes the script's own spelling and takes only timing from whisper, so this alone proves nothing about the audio |
| what the audio says | faster-whisper (base) on the master's B27 segment heard: "PA plausibility auditing", "PF problem formulation", "T.O. tool orchestration", "I.J. interpretive judgment", "E.I. executive integration". The spaced "P A" and "P F" were heard as one token each, so those two tags are timed by interpolation |
