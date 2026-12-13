# GDD-COVERAGE — The Little Flame Witch: Why It Is Built This Way

Agent-written (Claude Code), 2026-12-12, run 7. Which beat explains each top-level section of `GDD.md` (the committed
file at `57df00642`, 297 lines, sha256 `3e98b31b0cc6e6b19ef65d65dd2d65efd8e1df56082a0d26de7ff8f48e975f8c`), the exact
excerpt each board shows, and the status it gives. `gdd-evidence.json` is the machine-checked form; this file is the
reading of it. No section is excluded. Coverage means the narration explains the section; whether it explains it well
is a human review, not this file.

Status words, as on screen: **proposed** (in the design, not built), **implemented**, **tested**, **human-checked**,
**human decision pending**; **comparison** beats keep them apart in their cards.

| GDD section (line) | Beats | Excerpt shown (GDD lines) | What the film says | Status on screen |
|---|---|---|---|---|
| Vision (7) | B03 | 11 | promise vs two rooms; tested by input; the feeling is Zhefan's ("feels good") | comparison |
| 1. Design pillars (13) | B04 | 16–17 | pillars 2 and 3 tested and human-checked; 1 and 4 judged by eye | comparison |
| 2. Core gameplay loop (20) | B05 | 22 | moment to moment tested; the sitting and the reason to return changed | comparison |
| 3. Player experience goals (26) | B06 | 28–31 | G1 tested, G2 dropped, G3 pending, G4 in part | comparison |
| 4. Core mechanics (33) | B07, B08 | 40 | cast, the doubled interval, the dash added, the rock, two dropped; then game evidence | comparison; observed |
| 5. Systems (45) | B09, B10, B11 | 48; 190 | the proposed state machine became a tree; the tree in play; the audit before and after | comparison; observed; comparison |
| 6. Progression (54) | B12 | 60 | two rooms, not two or three levels; the heal spell dropped | comparison |
| 7. World and environment (58) | B12 | (same board) | the planned course vs the built rooms, a diagram labelled as such | comparison |
| 8. Narrative (68) | B13 | 70 | four planned scenes, three built, the tips card added | comparison |
| 9. Characters (72) | B13 | (same board) | the sprites, the great wolf at twice the size, generated portraits | comparison |
| 10. Art direction (78) | B14, B15 | 80 | the style changed to a backdrop by Zhefan's decision; game evidence | comparison; observed |
| 11. Sound and music (86) | B16 | 90 | the loop and five effects tested and heard; four sounds proposed | comparison |
| 12. Feature list (92) | B17, B18, B19 | 235; 231; 248 | the pitch ledger item by item: 4 delivered, 4 changed, 3 dropped, 4 added | comparison |
| 13. Out of scope (106) | B20 | 109 | "no save system" revised to one saved number, rules before code | comparison |
| 14. Technical requirements (114) | B23 | 117 | the export state: preset, pack listing, SHA-256, Zhefan's play; 1080p not measured | comparison |
| 15. Risks (122) | B24 | 124 | the 2D-to-3D risk resolved by its fallback; the look's cost measured | comparison |
| 16. Open questions (128) | B25 | 287 | three answered, D2–D4 by play, D1 pending | pending |
| Assignment 10 update (136) | B02, B11, B21, B22 | 144–147; 190; 192; 266–267 | the labels; the audit; the save rules and their tests; Zhefan's observation where the rock meets the save | comparison |

Game evidence (B08, B10, B15) is film 1's same-revision capture, reused with its hashes and labelled on screen as
scripted input, replay or held frame. The proposed course in B12 is drawn as labelled cards, never shown as gameplay.
