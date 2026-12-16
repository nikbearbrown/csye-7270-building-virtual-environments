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


## 2026-12-16 (run 8): the evidence ledger re-bound once, and the film's links

Agent-written (Claude Code). The film is not re-rendered: the master stays `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76`
(85,266,482 bytes, 667.700 s).

**What failed.** `./art godot-gdd --check` failed with "GDD hash mismatch" on 2026-12-16. The stored GDD hash
`3e98b31b…5f8c` matches no committed GDD.md in either line ending. It is the hash of a working copy with **mixed line
endings**: the 132 lines that came from the A9 copy (`00e171313`) in CRLF and the 165 lines added in `85b5972e2` and
`57df00642` in LF. `capture-src/build_evidence2.py:102` hashed the working copy's raw bytes (2026-12-13 and
2026-12-14); git's status did not show the difference because of `core.autocrlf`. A normalising edit on 2026-12-16
made the file uniform and broke the match. The 30 evidence text files had the same weakness (25 hashed as CRLF working
copies, 5 as LF), and the two capture mp4s in the list are **untracked media** (film media are not in git), so a fresh
clone could not have passed the check.

**What was checked before the re-bind.** All 21 excerpts exact against the edited GDD (ledger text and on-screen
text). The old hash is not on screen or in the narration (it appears only in this reel's records). The two capture
files are not shown as evidence: the capture segments are labelled "take session" / "take chase" with frames and
revision, and no beat shows their path, hash or the ledger (`role_note`, which names the ledger, is not rendered).

**What was done (Zhefan's decision to drop the two mp4 items; the rest as Zhefan set out).**
- `GDD.md`: two text fixes outside every excerpt (A10.7 "played by Zhefan: pending" → played, citing A10.9 and
  `PLAYTEST-2026-12-12.md`, third session; A10.8b's cast count → 21 at 30 fps and 22 at 60 and 144, as the
  `audit_hide_and_shoot` logs' `casts` field gives). Line count unchanged (297).
- `.gitattributes` beside `GDD.md`: `GDD.md text eol=lf` and
  `youtube/claude-liam-walker-magic-zhefan-a10-gdd/evidence/** text eol=lf`; renormalised. The evidence files' content in
  git is unchanged; only this machine's working copies changed from CRLF to LF.
- `gdd-evidence.json`, edited in place once, without rerunning `build_evidence2.py`: the GDD hash, the 30 evidence
  hashes as LF bytes (each equal to the sha256 of the blob git stores), and the two mp4 items removed. Their SHA-256
  values are in film 1's `CAPTURE.md`, line 68 (session) and line 72 (chase). The ledger's note says so.

| Item | Old sha256 | New sha256 |
|---|---|---|
| `../../GDD.md` (the document) | `3e98b31b0cc6e6b19ef65d65dd2d65efd8e1df56082a0d26de7ff8f48e975f8c` | `3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340` |
| `evidence/audit_hide_after_hit_run2_a9-code_60fps.log` | `b5a4d21879eb5a13164ef888e990877c7e25fc2a4d3e036e2353999620f0be22` | `c26214e52b7ab8f85c010ec4376a87768e2140a9030595ad04c086af7e1c6170` |
| `evidence/audit_hide_after_hit_run3_after-fix_60fps.log` | `95b015e6aa932ebe04fd49e21d4634930051f41637903d6a8c0b365c40c6686c` | `95d513dc711ee90d7465d6a7a837965d9f4906facb9c5a47f33e61c9f215da39` |
| `evidence/audit_hide_and_shoot_run5_30fps.log` | `e0b05ab3868d5b7aedfc54374fceb1ab668cf9cfa86525429838d608af8a51cc` | `18a2123a1eae474a2613b3bee584e76b47d6eecd002b8873933fba495587034e` |
| `evidence/audit_hide_and_shoot_run5_60fps.log` | `764434cff9da8ab3bd24fdff4270b00ecbf9eb4712bcf135dd299fbcc0889ff1` | `071d24096e9eac6e530011b2441b4213da8e90e3ba4ac83aac26f8ee3c651ee6` |
| `evidence/audit_hide_and_shoot_run5_144fps.log` | `2193fcc7ea6b38851269c538bd655ffe21766201d4ab9d0592086c4678f6d768` | `dc56a8d92d5f1ebc43d40254c44bd9ce7ad4c0edaee34cc040b687dbc250f3b2` |
| `evidence/handoff_run5_fight_ticks.txt` | `cad737c127152e1edfa8d3e63a539e1472c0082d92c6a9d5bf614c8fc97a6fd6` | `067521a0f3b1c276cd48cc8df270e6d00776185454e7b4238b9904d7ce8da0ce` |
| `evidence/film1_session-result.txt` | `1d5d2fda743d5ed9f8a45b8ac4dfafa5c8481805cac90d0f07f9e2ef24426d0d` | unchanged |
| `evidence/run7_start_SUMMARY.txt` | `d6f74f8d1cc3d0e0f7bc8c5edd1df5e98d8b222e32492465a720541edf504b35` | unchanged |
| `evidence/run7_real-userdir-before.txt` | `16c03e0cf22d054353a0dcb7ce206dc578c48283e188daa27d24d994cd3bff73` | unchanged |
| `evidence/run7_real-userdir-after.txt` | `16c03e0cf22d054353a0dcb7ce206dc578c48283e188daa27d24d994cd3bff73` | unchanged |
| `evidence/test_save_roundtrip_60fps.log` | `9ad3223f480490b55a015071b5cb2b129904e16b70cc5b0c6e7cd7f8749e9875` | `42aaf596cfb83ab0510220aab86658f4a731ae145f9e78fa76a1f979fc76b9cf` |
| `evidence/test_save_missing_60fps.log` | `11ee0b39c7966da9c6ca3a08c51fc92a92127e745bb7b0cb73260191317063f8` | `b5aeca41fa986417a2686dafdc92b8f4455674602bedf8cfa017d7eb817a87e6` |
| `evidence/test_save_corrupt_60fps.log` | `03c5e6cadac1c1137b6bc84926ba6e24611d06c8d28db9753ce4195834f7a8e7` | `8f33f0a63176ecc49712296214c2c0c2ac66195c5d82e3fb85576be838fe8f58` |
| `evidence/test_save_newer_60fps.log` | `dbee1d29d1ff42f02eed6fd82912da90079f41da085d00452ca190786046884a` | `3d8db99f66f328c2150f0a78f8c0f64497dc35476cd7f03c7fc265dfdb945587` |
| `evidence/test_save_unwritable_60fps.log` | `822a136efb452da37104fe73c2f57b44bfebd262889a9d84b2672360e2b85038` | `fd2906bcd35e91f548e700d9052a1e79c96ff0483510246815d5a80efb52d31f` |
| `evidence/test_save_pause_time_60fps.log` | `6cf575616bc4c75ec98c64ce92a30347a4855d3eb56d4c9b4215b600268d5219` | `336843f2041273d1fcbdab606f4948dfec83ab714abb90ffe875f714fce5b393` |
| `evidence/test_save_isolation_60fps.log` | `5571816d6e1806c77a7cd61ae2641044f0431690ef5f593bb8a35e31c849d76d` | `9ffe0838d4cca8ac8338b20b939975de7da03161a458bc9441adef3d1dc5b470` |
| `evidence/test_boss_rules_60fps.log` | `db1fbbd9a82e8a42625902895e9843495af499bcf8e1b406beb3cda3fdcd6623` | `df991073715dd3713bdef311ad0591dcead13e154df656ccec16e891ce607042` |
| `evidence/test_boss_rock_sight_60fps.log` | `cae7dd0753cf4e2a37b46fa6cc828cc5eeb695a8c2bccc33ecd4540b1e95c669` | `f573861995ea272551624aea1f52ab28324a1245a3b00d9543684bc5cc7e5892` |
| `evidence/test_dash_60fps.log` | `757987a7165b2972e99f7f29c992a792d89e0532d5c5d3e981dd2c1c78e6d15a` | `a2b6a1f07a830fa5832d91106e3533ed5fa270ee000002a537dcdedddf280e4a` |
| `evidence/test_story_scenes_60fps.log` | `73b0a07a585ee344f21fe049857910b280cdce717b53d1332f2b5b74d5adcf56` | `12eb177b6502ba59ff0fea251daf35bd1d67797a748c125e489420b4ef064970` |
| `evidence/test_session_60fps.log` | `0310a3d7792046ec11c27b6d53facabe44ce226dcac70ecff4cc5128a688da1e` | `e37f8e8aca2b007a1fb14672f061385682dd0c655ad633081fe64938514881b2` |
| `evidence/export_pack_3_listing.txt` | `29ef141eaa7f17129e9c9bd11be1baaf89c91406e99542d4e010e0d17756072e` | `8d98b3f6a3c92eef473e9b7444280ab358b0a6f34e46bd6f6ae9fb2ba4e4c957` |
| `evidence/export_release.log` | `6ccdda6584c962d65fbb0705e1ec1f57c3fb5f285653d16882f1501a78973476` | `635797975d1033a8de8e36c3688d398ddc445ced81154e527d8970f72de89706` |
| `evidence/PLAYTEST-2026-12-12.md` | `67c13f620dd903bc5a2af4c0fef75358e9bcdd9a93268a4d6f58852bf23c3911` | unchanged |
| `evidence/test-report_export_section.txt` | `14071f74044e2d71c962c39bc299155386eda3645007dd78263d741343b620d5` | `90246839760c2be356248bd26db0c6c345a53a4ab6bd012500d46b9c71c8ddaa` |
| `evidence/performance_frame_time.txt` | `a513b11689715ecfb71ee4051f453e4add9821ec12e05d9844f9fc4001b641c9` | `519145bc91e5f9b499088934aa09208fc892de5bb3025e7e44a65c8a558eef15` |
| `evidence/test-report_evening_update.txt` | `9a5258a5e5a24aeabfe5fadfa7588159b183ea810c91c5595685ce37c1a81dee` | `8ac4f256d5b81be73fc795196ad3bda52160f7cfac8a8ea4b22e8691b6f8e340` |
| `evidence/frictional_five_capacities.txt` | `855e28a6a5bac8054b5cfcd738d0003687873334348136bb1c1079f84b80f43b` | `01a2468ad5f2404dc9968d1451ee13edc03ae6b9f464aa854021272da5eda7f2` |
| `evidence/commits.txt` | `ca8d97b2236e50fb5baf3ede6c1ea0432ee26815e2105cf61da28308d5959104` | `3b652b4249f5744e1132d5c87aeb2a2e718b169805e2582090d15c16e5dd639c` |
| `capture/session.mp4` | `62ce667d8f4ea9593ba1837a77c6b3f0f50e22dadbeec75f48acfbd9e7c46938` | removed |
| `capture/chase.mp4` | `91e804ca44a320978c3d355970d5fabfdef10d1921b2c26c7ed995b8dc556103` | removed |

| Check | Result |
|---|---|
| `./art godot-gdd --check` (toolkit unchanged) | PASS `{"sections": 18, "excerpts": 21, "evidence_files": 30}`, exit 0 |

**Links** (Google Drive, anyone with the link can view; Zhefan opened both in a private window, `HANDOFF.md` run 8):
this film, `claude-liam-walker-magic-zhefan-a10-gdd.mp4`, 11:07.7 (667.700 s), 85,266,482 bytes,
sha256 `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76`:
https://drive.google.com/file/d/1fMRTd4MkZHs4bJi0tluq_VrRnNg5cT71/view?usp=sharing

Watched (Zhefan's words in run 8's prompt): Zhefan watched this final export in full and listened to the Verdict (from
10:06) at normal speed: the five capacity names are correct. The film on Drive shows 11:07, the corrected master.

**Second re-bind, 2026-12-16 (run 8), at Zhefan's request** (Zhefan changed their "once" rule; no re-render). `GDD.md`'s
revision-6 status rows (M4, S5, S6, N2, A5) and D2-D4 were updated to match A10.9's evening update, each citing
`PLAYTEST-2026-12-12.md`, third session (Zhefan's decision); no excerpted line changed (lines 146, 248 and 287 are
quoted and stay as written, so D1's line still reads "not yet played (pending)"). The ledger's GDD hash, in place:
`3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340` → `3d2f76494a9f9012d13fbd9bec9ecd7b1ca103f1cb5c8438acb22c8d76a1e0cb`. The 30 evidence hashes are unchanged. All 21 excerpts exact; `./art godot-gdd --check` (toolkit
unchanged) → PASS `{"sections": 18, "excerpts": 21, "evidence_files": 30}`, exit 0.
