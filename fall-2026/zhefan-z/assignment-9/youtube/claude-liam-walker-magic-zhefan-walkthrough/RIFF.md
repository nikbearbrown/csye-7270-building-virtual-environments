# RIFF — what is on screen, the mechanism, the trade-off

Agent-written (Claude Code), 2026-12-09. Riff on the captures, after inspecting them: contact sheets of each take
(frames 3–300) and sampled frames of every built gameplay clip were viewed before the narration was written. Liam
narrates as Liam, in for Bear (Kokoro `am_onyx`), not as a game character. The source-code facts are marked as such
in the narration ("from the game's own file"), and judgments of feel and fun are left to Zhefan.

| Beat | On screen (inspected) | Mechanism | Trade-off / why it matters |
|---|---|---|---|
| B07 | Held frame 60: the player behind the rock; "Patrol (RUNNING)" and "Root > Patrol" above the wolf; gold circle; ray red up to the rock | The attack branch's condition fails (not visible), the chases fail (not hit, not visible), so the root Selector reaches Patrol | The debug view is just the active path printed: cheap because the tree already knows it |
| B08 | Real time: F3, walk out, red wind-up, lunge, recover, a second cycle; hearts 5 → 3 → 1 | R1, R2, R5 | The whole fight's rhythm at normal speed: is the wind-up readable? Zhefan's eyes, not this film, decide |
| B09 | 1/8 replay: the ray turns green inside the circle; leaf Patrol → Telegraph (Root > Attack branch > Telegraph); red line, eye glow; lunge; recover | R1 within one decision tick | A tick-exact switch is testable; the replay shows it without claiming it is real time |
| B10–B12 | Red wind-up; fireball; white flash; Stagger; ARMOURED in gold; gold wind-up; A then Space; the lunge misses; HP 5 | R3 and R3 revised | Interrupt once, then dodge: closes the stagger lock found by the R8 test, at the cost of a fight that needs movement |
| B13–B14 | Player at 440 px behind the rock casting; the first hit → Chase (Hit chase branch) at 165 px/s; telegraph; stagger | R8 | The playtest fix: being hit is information even without sight |
| B15 | Gold wind-up; hits keep landing; DEAD; "THE GREAT WOLF FALLS" before any lunge | R7; the far-side gap | Honest failure: the fix made distance riskier but a still caster still wins. Shown, not hidden |
| B16 | Pause (leaf "Pause (RUNNING)"), Chase, red Telegraph; a hit flash mid-Lunge with the leaf still Lunge; hearts 5 → 3 | R6 revised; R4 | Damage does not cancel a committed action: the lunge stays a commitment for both sides |
| B18, B20, B22, B24 | Replays and held frames after each code beat | The line just shown, as behaviour | Code → behaviour, the same order a learner debugs in |
| B25, B27 | Real terminal output, verbatim lines | The checks drive the game through its real loop | The sentence is the hint; the `{...}` is what was observed (the tryout's third change) |
