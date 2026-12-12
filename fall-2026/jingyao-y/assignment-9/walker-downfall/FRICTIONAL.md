# A9 · Execution log

Retrospective agent record, 2026-12-12. Earlier assignment notes remain in Git history. These are engineering observations, not a student reflection.

| Attempt and expectation | Observation | Response and evidence |
|---|---|---|
| Use a mesh directly below GameManager for F3. | The fixture freed that node during field cleanup. The trace could not read visible. | Keep a Node3D parent and put the drawing child below it. 816831e5 records equal hashes on both 300-tick traces. This checks a specific replay. |
| Test the line of sight by moving a wall and the player in the same step. | The solution entered pursuit during the wall test and stayed there during the leash test. | Stage the wall while the player is outside range and move the actors before lifting it. Compare both ex1 logs. |
| Send clicks only to the offscreen viewport. | F3 worked. The player stayed at the spawn point in the pilot. | Also send the mouse button to the input singleton. logs/a9_field.log shows movement and all three states. |
| Follow a city post for a full 20 seconds. | The field unloaded and the target was freed after the usable section. | Use only seconds 0–9. Limit the driver to 270 frames and check validity. At 6 s the nearest post was inactive despite four pursuers. |
| Review the first rendered code cards. | The theme default labelled GDScript as Python. | Specify the language and re-render B08–B10. See logs/a9_labels.log. |

The student selected the existing enemy system and chose to skip the learner trial. Earlier prompt records and the brief document the learning plan. Claude Code produced the earlier rule checks. Codex implemented the overlay, probes, labs, shot drivers and documentation here. The handout reuses the brief and is not evidence of new student-authored explanation. No student review, personal play experience or external reviewer feedback is inferred.

## Follow-up evidence

The after sweep had 12 nonzero exits. Agent reruns of the four newly failing suites yielded combat 0, bridges 0, loot 0, layout 0. The second guard repeat failed at 9 m despite a 7 m trigger. The evidence does not isolate a cause. The old test and the gameplay rules were left intact.

The first export failed the visual gate on five sparse cards. The second layout added context, data and an episode label. See first-qc.md and _qc/REPORT.md in the film directory.
