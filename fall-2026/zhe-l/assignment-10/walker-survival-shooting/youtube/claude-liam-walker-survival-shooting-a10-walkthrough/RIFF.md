# RIFF — Liam's commentary on the captures

Riff rule: inspect the take first, say what is on screen, the mechanism behind it, and one useful trade-off. Source-code facts are said as code; design reasons are said as the author's or the brief's, not as Liam's. Scripted play is never called a playtest. Every number below was read from the take logs (`capture/*-inputs.jsonl`, `*.tsv`) or from frames before writing.

| Artifact + time range | Observation | Interpretation / source | Narration | Next experiment |
|---|---|---|---|---|
| run1 f0–304 (B02) | Arrows move focus, Enter on Start game; camera turns, she stands up | start screen sits over the base, which is already loaded from the save (`game_flow.gd` `open_title()`) | "The start screen works by keyboard alone." | Try a gamepad: is focus reachable without a keyboard? |
| run1 f308–576 (B03) | Short Tab one hand + clickable copy; long Tab two hands, desktop | one hand keeps walking, two hands give the full computer — the core trade | "Short press … Long press … Long again puts it away." | Walk with one hand and try every app: which ones need two? |
| run1 f808–1168 (B04) | Deploy menu, Escape cancels, Enter loads raid map 1 | sortie is a save moment (`game_flow.gd` line 111) | "the game saves on the way out" | Quit during the raid: what does the next launch show? |
| run1 f2729–3251 (B06) | SUSPICIOUS at 38.0 m (f2848); DISCOVERED at 9.95 m (f3160) | A9 sight table 50 / 10 m shortened by the exposed share | "At thirty-eight metres … nine point nine five metres: Discovered." | Approach crouched behind cover: does the distance shrink? |
| run1 f3252–3706 (B07) | level NONE at f3407, state still DISCOVERED, shots continue | state ≠ sight level; 10 s lost timer; no health component | "keeps firing at the last place it saw her. No bullet does damage." | — (damage is planned) |
| run1 f3707–4026 (B08) | SUSPICIOUS → blocked by column ~6 m short → look around → PATROL f3985 | blocked counts as arrived; single forward ray, no pathfinding | "the column stops it six metres away; that counts as arriving" | In planning runs it stayed pressed against the column (`_qc/defect-evidence/drone-stuck-w150.jsonl`): find which approach angles do that |
| run1 f4518–4928 (B09) | backpack shows 3 screws; floating "Screw" labels over the tablet | world-space labels drawn above the tablet's layer — a defect | "One bug: the floating Screw labels draw on top of the tablet." | Hide world labels while the tablet is up |
| run1 f5508–5775 (B10) | lights off: F3 table 25 / 7.5 | darkness halves suspicion distance | "drops from fifty and ten metres to twenty-five and seven and a half" | Approach in the dark to 8 m: still undetected? |
| run1 f6813–7137 (B12) | "Unlock failed — You left the lock's range. The signal was lost." then SearchPage ~3 s later | the failure returns the player to search, not to a lockout | "Now a failure, on purpose … Locke is searching again." | Walk away and come back before the timer: does it recover mid-capture? |
| run1 f7138–7756 (B13) | period 4 s (read from data by the script), cycles 1 and 2 marked, digits 9 6 8 5 | the author asked for both cycles so a player can check one against the other | "The script picks a four-second cycle, read from the game's data; a player would try periods." | Give a new player the analyzer without hints: how long to find the period? |
| run1 f8022–8395 (B15) | countdown in the green zone; base after 10 s | `extract_seconds = 10`; arrival saves | "Ten seconds inside, with a countdown" | — |
| run1 f8721–9228 (B16) | "Screw 3/0"; desk and crate placed; R turns the crate | costs are placeholders | "Every recipe asks for zero" | Set one real cost and check the refund on dismantle |
| run2 f0–473 (B17) | desk and crate behind the start screen in a new engine run | window close saved them | "the save is read before the menu appears" | Kill the process instead of closing: what is lost? (autosave is every 10 min) |
| run3 f218–802 (B20) | crate opens empty; dismantle → parts crate, empty refund | refund = recipe cost = 0 | "The refund is empty, because the recipe cost nothing." | — |
| run3 f1062–1659 (B21) | memo text and ink from run2 present; Clear ink; save prompt; rename | memo saves `content` and `ink` | "The memo from the second run is still there, text and ink." | — |
| layers f0–790 (B23) | landing puff at f96; lights off/on; no light-dust specks visible in 4K crops | A6 effects only in `maps/test_all/base.tscn` | "its specks are too small to see in these frames, so I won't claim it" | Wire both effects into the base map so the menus reach them |

Not riffed, on purpose: whether it is fun. Only the author has played it; that call is his.
