# RIFF — what is on screen, the mechanism, the trade-off

Agent-written (Claude Code), 2026-12-12, run 7. Riff on the three takes, written from their marks and tick logs and
checked against sampled frames of the built beats and the final contact sheet (`CHECKS-REPORT.md`). Liam narrates as
Liam, in for Bear (Kokoro `am_onyx`, the A9 voice), not as a game character. Judgements of feel, fairness and fun are
left to Zhefan; the film says Zhefan played the exported game and quotes no more than `PLAYTEST-2026-12-12.md` says.

| Beat | On screen | Mechanism | Trade-off / why it matters |
|---|---|---|---|
| B03 | Title over the drifting 3D cave; focus ring on Start; Down, Up, Enter | `grab_focus.call_deferred()` on scene start | Keyboard-only menus work only if focus is set on every entry; B18, B20 and B24 show it again after a quit, the gallery and the pause menu |
| B04, B11, B17 | Portrait dialogue boxes, one or two lines | Story scenes pause the tree; any key advances | Short and skippable (B21): the story never holds play hostage |
| B05 | Hearts, the controls line, two bars over her head | The bars read the same cooldowns the cast and dash use | Readable with the sound off; the fireball bar is "ready" exactly when a click would cast |
| B06, B24 | Pause menu; focus Resume; Title in the boss room | `get_tree().paused`; focus set when it opens | A paused wind-up resumes with the same remaining ticks (test_boss_pause); Title starts a fresh tree |
| B07 | The 3D cave in parallax behind the 2D layer; the four-frame run | A 3D viewport behind the 2D canvas; AnimationPlayer `run` | HD-2D by the fallback the GDD named: the look changes, collision and every test do not |
| B08 | 8.5 s of game sound, no voice | Movie Maker's own audio track | The only beat with game audio: the viewer hears what the layers sound like, then the film goes quiet again |
| B09 | 1/6 replay: trail, burst, white flash | A6 particles; the wolf's flash uniform | Earlier layers still work inside the finished game |
| B10 | CLEARED, then the tips card | The card is shown before the before scene; the tree waits | Teaches the dash and the colours before the fight, not during it |
| B12 | Walking into sight and range; three lunges; Out of HP; reload | Sight and range on the same tick: wind-up at once | A real failure: no chase to warn her, because she walked into range; the reload gives a fresh tree and skips the card |
| B13 | F3: leaf, path, circle, ray; red wind-up; INTERRUPT! | Stagger outranks Attack in the tree | Red means "hit me now"; the floating word says the hit counted |
| B14 | Gold wind-up; ARMOURED; behind the rock, half transparent; the lunge stops at the rock | Armour flag; the rock on a layer only the great wolf collides with | The rock is defence only: it stops her fireballs too (revision 5), so hiding buys time, not damage |
| B15 | 1/10 replay: Shift on the 43rd tick, through the wolf | Six invulnerable ticks, 60 px | Exact timing, a 2 s cooldown: the dash is a read, not a panic button |
| B16 | The fall; Time / Best / NEW BEST | The room counts its own physics ticks; the tree knows nothing of saving | The failed try is not in the time: the clock restarts with the room |
| B19 | New process, best time on the title | Save read at start, version first | Persistence shown the only honest way: a second launch |
| B20 | Gallery walk; stopped at x −1.95 | `StaticBody3D` box on the A3 rock | The A3 assets and 3D collision live in the finished game, apart from the 2D rooms |
| B22 | Out from the rock; pause, chase, wind-up; back; the lunge stops at the rock | Sight chase: visible → seeded Pause → Chase | The seeded pause is the only randomness, so the take replays exactly |
| B23 | A hit, back behind the rock; the wolf waits at the rock and patrols after 180 ticks | Hit chase above sight chase; no Attack without sight | Zhefan's original prediction, holding after the rock fix (the GDD film shows the audit) |
