# GDD-COVERAGE — claude-liam-walker-survival-shooting-a10-gdd

Document: `GDD.md` at course-repo commit b7b10e38 (SHA-256 `42b034ffc958ad31504d10305a4abd9f603c28b58651969ea308a00d0e8917f2`). Game: ea8df69b.
Every `## ` section is narrated; none is excluded. Status words follow the GDD's own four labels; the film's
design_status per beat is one of proposed / implemented / observed / pending / comparison.

| GDD section | Beats | Beat status |
|---|---|---|
| Status labels (one per feature) | B02 | B02: comparison |
| 1. Metadata | B03 | B03: pending |
| 2. Vision | B04 | B04: comparison |
| 3. Design pillars | B05 | B05: comparison |
| 4. Core loop | B06, B07, B08, B09 | B06: comparison, B07: observed, B08: observed, B09: observed |
| 5. Player experience goals | B19 | B19: pending |
| 6. Mechanics | B10, B11, B20 | B10: implemented, B11: observed, B20: implemented |
| 7. Systems | B15 | B15: implemented |
| 8. Progression | B18 | B18: proposed |
| 9. World | B17, B08 | B17: implemented, B08: observed |
| 10. Narrative | B18 | B18: proposed |
| 11. Characters | B17 | B17: implemented |
| 12. Feature list (one label per feature) | B21, B10, B12, B14, B23 | B21: comparison, B10: implemented, B12: implemented, B14: comparison, B23: observed |
| 13. Non-goals | B22 | B22: comparison |
| 14. Technical | B16 | B16: comparison |
| 15. Risks | B16 | B16: comparison |
| 16. Open questions | B25 | B25: pending |
| Appendix A: test list (2026-12-21, `after-pack/summary.tsv`, the whole suite run twice before repacking, runs 1 and 2 identical) | B21 | B21: comparison |
| Appendix B: feature IDs by status | B21 | B21: comparison |
| Appendix C: places where the .docx and the current game disagree (listed for me; Claude did not change the .docx) | B26 | B26: comparison |
| Revision history | B26 | B26: comparison |

## Exact excerpts

| Beat | GDD line | Excerpt (start) |
|---|---|---|
| B02 | 16 | "Has a test or not" was decided after grepping `godot/tests/` for the function names and n… |
| B03 | 36 | **Four human gates (Zelda):** vision, systems, world, scope. A Claude draft does not count… |
| B04 | 48 | - **One sentence (.docx 1.1):** In a post-apocalyptic city, live hidden in the subway, bui… |
| B05 | 58 | / P-1 / The tablet is one of the main gameplay and interaction elements; different softwar… |
| B06 | 66 | .docx 1.5: **base preparation → raid → explore / fight / scavenge / tasks / trade → extrac… |
| B10 | 386 | / F-92 / State machine: patrol / suspicious / spotted, after losing the target for 10 s go… |
| B11 | 163 | - **Edge cases:** ① directly below is a blind spot (no close-range zone added); ② seen and… |
| B12 | 411 | / F-113 / Four save files, save moments, write .tmp first, corrupt / newer-version handlin… |
| B14 | 274 | / F-12 / Protagonist sitting on the steps / standing straight up animation (changed from t… |
| B15 | 205 | / S-1 / Body + brain / The brain fills in an intent every physics frame, the body carries … |
| B16 | 467 | - **Human judgement and automated tests kept apart:** picture, feel and fun can only be ju… |
| B17 | 232 | - **Raid map 1:** Assignment 9's `maps/drone_test/drone_test_layout.tscn` (a copy of the s… |
| B18 | 219 | .docx chapter 9. There is **no progression system at all** in the game now.… |
| B19 | 80 | The .docx has no separate "player experience goals" section. Each item below is the meanin… |
| B20 | 94 | Each mechanic lists: player purpose, input, state, rules, output, edge cases (at least 3),… |
| B21 | 442 | **Total:** tested 60, implemented 20, proposed 45, human decision pending 13 (138 items in… |
| B22 | 451 | / Pausing in-game / .docx 10.4 /… |
| B23 | 440 | / F-138 / Windows desktop export preset (excludes `tests/`) / implemented (export succeede… |
| B25 | 488 | Listed by source; all are my design, Claude does not answer them for me.… |
| B26 | 585 | 5. **Enemy AI states:** .docx 8.3.2 has normal / questioning / alert / spotted / engaging;… |

## Kept apart

- **Tested** (GDD label): an automated test names it; shown with the test's real output where the film says so (B11, B13).
- **Implemented**: in the game, checked by hand or screenshot; the film shows it in scripted-input footage, which is not a playtest.
- **Proposed**: written, not built (progression, tasks, trade, story) — B05, B06, B18.
- **Human decision pending**: four gates, experience goals, death, 40 open questions — B03, B19, B25. The film does not answer them.
- **Observed in this film**: what the scripted take and the 2026-12-21 test runs showed (B07–B09, B11, B13, B23).
