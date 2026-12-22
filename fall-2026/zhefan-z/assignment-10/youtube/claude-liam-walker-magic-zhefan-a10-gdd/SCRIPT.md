# SCRIPT — The Little Flame Witch: Why It Is Built This Way

Narration as voiced (Kokoro `am_onyx`, Liam in for Bear, the A9 voice), beat by beat, with its start time in the film. Written by Claude Code (agent) from the records listed in FACTCHECK.md; Zhefan has not edited it. Lengths are each beat's narration rounded up to whole frames at 30 fps, as the toolkit's compile.py cuts them.

## B00 · ASK · 0:00.00 · 17.67 s

Jambo, this is Liam, in for Bear. Today, the design behind a finished student game: Zhefan's Assignment Ten, The Little Flame Witch. The first film showed what the game does. This one walks its game design document: why it is specified that way, and what the evidence says. The prompt on screen is an illustrative reconstruction, not a transcript.

## B01 · BLUF · 0:17.67 · 26.53 s

What was built: two rooms, level one and the great wolf's den, played in 2D in front of a real 3D cave; a title, a pause menu, three story scenes, a saved best time, and a Windows export that Zhefan played. What remains proposed: a boss theme and three more sounds. What was dropped: the heal spell, the traps, the campfire. Why return to the document? Because a pitch is a set of hypotheses, and this film keeps proposed, implemented, tested, and human decisions apart.

## B02 · BODY · 0:44.20 · 27.23 s

First, the vocabulary. The document's Assignment Ten update labels every item by its evidence. Proposed: in the design, not built. Implemented: in the code and scenes, with no automated check of its own. Tested: checked by a committed test through the real game loop. Human-checked: Zhefan played it and recorded it. Human decision pending: it waits on Zhefan. And dropped: decided against, with the reason given. Everything above that update is version two point oh, kept as written.

## B03 · BODY · 1:11.43 · 28.03 s

The vision, in one sentence: a short action run for players who like aiming and reading enemies; a small fire in a big dark; wolves that warn before they strike. Version two point oh promised two to three levels, and campfires to restart from. What exists is two rooms, and a fall or zero HP reloads the room. The run from title to end screen is tested by input. Whether it delivers the feeling is Zhefan's to say; after playing the exported game, Zhefan's words were: feels good.

## B04 · BODY · 1:39.47 · 27.93 s

The pillars. Every failure is fair: so every attack warns first. The great wolf's wind-up lasts forty-five ticks, red when a hit can interrupt it, gold when it is armoured, and the rules test checks it at three frame rates. Readable at a glance, even muted: so the warnings, INTERRUPT, ARMOURED and the two cooldown bars are visual, and Zhefan checked them with the sound off. The other two, fire as the only warmth and a small witch against a big threat, are implemented in the look and the sizes, and judged by eye.

## B05 · BODY · 2:07.40 · 21.80 s

The core loop. Moment to moment: move, jump, aim and fire, and read a wolf's growl. That is built and tested: a hit during the small wolf's growl cancels its lunge, and a hit during the great wolf's red wind-up staggers it. In one sitting, the plan ran through a campfire and a chest; both were dropped, so level one leads straight to the great wolf. And the reason to come back changed: version two point oh had no save, and now a best time is saved.

## B06 · BODY · 2:29.20 · 19.43 s

Four experience goals, four different answers. Small but capable, when a fireball cancels a lunge: tested, and human-checked. Safe and warm at a campfire: dropped with the campfire. Tension at the great wolf's entrance: implemented, with a before scene, but no person has recorded whether it creates tension; that is pending. Relief when it falls: implemented, and human-checked in part.

## B07 · BODY · 2:48.63 · 27.73 s

The mechanics. Cast was built in Assignment Seven, as quoted. Two things changed after Zhefan's playtests. In the boss room the fireball interval is doubled, from point three five to point seven seconds, because in Zhefan's first playtest, holding attack won. And a dash was added on Shift: a tenth of a second, sixty pixels, no damage while it lasts, two seconds to recover. The rock became a hiding place that stops her fireballs and the wolf's body. Heal and interact were dropped.

## B08 · BODY · 3:16.37 · 18.00 s

The two moves that make the fight, observed in a scripted take from the first film. A hit during the red wind-up: a stagger, and INTERRUPT. And the dash: on the wind-up's forty-third tick, through the wolf as its lunge begins, with no damage. Both are tested at three frame rates. Whether the dash makes the game easy again is still open in the document.

## B09 · BODY · 3:34.37 · 21.63 s

The systems. Version two point oh proposed the great wolf as the small wolves' state machine, scaled up. It became a behaviour tree, written from scratch in Assignment Nine, in priority order: die, stagger, attack, the hit chase, the sight chase, patrol. Its rules, R one to R eight, are thirty-six checks at three frame rates. And Zhefan checked it in play: at the edge of its sight, and coming out during a chase, it reacted as expected.

## B10 · BODY · 3:56.00 · 17.57 s

Here it is in the finished game, from a third scripted launch with the debug view on. Hidden behind the rock, it patrols. Seen beyond its range: a seeded pause, the chase, the wind-up, and the lunge stops at the rock. Then hit: it chases without sight, reaches the rock, and never attacks a player it cannot see. Then it patrols again.

## B11 · BODY · 4:13.57 · 30.73 s

Zhefan's audit. Before any fix, Zhefan predicted that after a hit, with the witch hidden behind the rock, the wolf would stand by without attacking. The audit, run on the Assignment Nine code, said no: the wolf walked into the rock, its eye ended up inside the rock's box, and a ray that starts inside a shape ignores it, so it saw through and wound up at tick ninety-six. Zhefan decided the fix: the rock blocks sight even from inside, and stops the great wolf's body. Rerun after the fix: a hundred and eighty ticks of chase, no wind-up, then patrol. The prediction holds.

## B12 · BODY · 4:44.30 · 20.17 s

The world and its progression. One cold cave, told in two to three short levels, the plan said, with a heal spell found in a chest at the end of level one. What exists: level one, with a pit and a small wolf, and the great wolf's den. The heal spell, the traps and a third level were dropped for time; the chest stands in the 3D Gallery instead. The world's one rule stays: warmth comes only from fire.

## B13 · BODY · 5:04.47 · 20.40 s

The story, as quoted, planned four short scenes. Three were built: the opening, the great wolf telling her to turn back, and the wolf letting her pass. The campfire scene went with the campfire. A tips card was added before the boss. All of them are skippable, and tested by input. The characters are implemented: the witch's sprites, the wolves, and the great wolf at twice the size, with Zhefan's generated portraits.

## B14 · BODY · 5:24.87 · 22.83 s

The art direction asked for sprites standing in a lit, low-poly 3D cave. Section fifteen named the risk, and the fallback: keep the 2D gameplay, and make the cave a backdrop. Zhefan chose the fallback, and insisted the cave stay, calling it this game's feature. So the 3D cave is drawn behind both rooms and the title, with depth of field, fog, light shafts, fire light and the Assignment Three props. Hit-stop and a boss title card were dropped.

## B15 · BODY · 5:47.70 · 12.93 s

The backdrop, observed in the first film's take. In level one, the cave moves behind the 2D layer as she walks, with the crystals and the chest in it. In the boss room, the rock is the Assignment Three rock, matching its collider.

## B16 · BODY · 6:00.63 · 17.97 s

Sound. The quoted rule is that sound follows game state and never decides it, and that each event sounds different. The music loop and five effects from Assignment Two are in, tested, and Zhefan played the exported game with the sound on. The boss theme, the growl, the boulder's rumble and the campfire crackle are still proposed, not built.

## B17 · BODY · 6:18.60 · 15.57 s

Now the pitch ledger, item by item. Four were delivered. The great wolf boss, tested and played. A title and an end screen, tested by input from the title to the end. The Windows export, played by Zhefan. And a test report for the slice, which a stranger can rerun with one script.

## B18 · BODY · 6:34.17 · 18.90 s

Four changed. The two to three 3D cave levels became two rooms, 2D in front of a 3D cave. The sprites placed in 3D stand in front of it instead, and inside it only in the 3D Gallery. The look kept depth of field, fog, light and sparks, and dropped hit-stop and the title card. And the four story scenes became three, plus a tips card.

## B19 · BODY · 6:53.07 · 17.03 s

Three were dropped, all for time: the heal spell, the spikes and boulder, and the chest-and-campfire rest point, though the chest appears in the 3D Gallery. And four things were added that the pitch never named, after Zhefan found the game read well but played thin: the dash, the read-the-move text, two cooldown bars, and the tips card.

## B20 · BODY · 7:10.10 · 18.53 s

Out of scope, version two point oh said: no save system. Zhefan revised that: save exactly one thing, the best time to defeat the great wolf. And the save rules were written into the brief before any save code existed: the brief commit first, the save code a run later. Everything else stays out: multiplayer, levelling, a web export, and saving progress.

## B21 · BODY · 7:28.63 · 31.13 s

The rules. One file, version one, the best time in whole physics ticks, so nothing rounds. Version is read first. A missing file means no best time. A corrupt one warns, is kept under another name, and is treated as none. A newer version is never overwritten. An unwritable folder keeps the best in memory. Seven suites, fifty-six checks, test those cases. Every run points the app data folder at a scratch folder, and the real save folder's ninety-six files hash the same before and after. Zhefan quit, relaunched, and saw the best time on the title.

## B22 · BODY · 7:59.77 · 31.70 s

Where the rock meets the save rules, Zhefan's observation from playing the exported game: if you hide behind the rock and wait for the cooldowns, the best time gets longer; to get a good time you have to combine the skills. The rock is safe; the best time rewards risk. The scripted evidence agrees, and sits beside it. Hiding never wins: twenty-one or twenty-two casts, the wolf still at ten HP, at all three rates. The fights that win peek out: six hundred and thirty-one ticks, and seven hundred and seventy-five. The first film's skill route took six hundred and eight. A script, not a person.

## B23 · BODY · 8:31.47 · 31.70 s

The technical target: a Windows desktop build. The export preset is committed: Windows Desktop, Forward plus, no credentials. The pack listing was checked three times; the third pack is right: two hundred and thirty-seven files, nothing from tests, teach, youtube or logs, no markdown. The release program's SHA two-fifty-six begins eight two A D three seven. Zhefan double-clicked it and played a full session: export-ready, verified by a person. Frame time was measured at six-forty by three-sixty, not at the document's 1080p target.

## B24 · BODY · 9:03.17 · 19.07 s

The risks. The biggest, as quoted: moving the 2D game into 3D could break what worked. The fallback the document named was taken, and every earlier suite kept its count. Scope: two levels, as the plan allowed. And the cost of the look was measured: in the boss room, about point seven milliseconds a frame with the backdrop, point three five without, at six-forty by three-sixty.

## B25 · BODY · 9:22.23 · 20.10 s

The open questions. Backdrop or 3D bodies: backdrop. Two levels or three: two. Do the sprites read under depth of field: Zhefan's look checks say yes. The later ones, on the warnings, the export and the edge of sight, were closed by Zhefan's play. One stays open, as quoted: does the dash make the game easy again? Zhefan's words on the best time point at an answer, but the document does not claim one.

## B26 · CLOSE · 9:42.33 · 23.63 s

Who owns what. The AI organized the requirements, traced every claim to a file or a log, ran the checks, and made these films. Claude dot A I drafted the brief's text from Zhefan's decisions; Claude Code built and tested. Zhefan owns the purpose and the scope: every revision, the ledger's changes and drops, the rock as a hiding place, the cave as the game's identity. And Zhefan owns the judgements no check can make: whether it is fair, readable, and worth playing.

## B27 · VERDICT · 10:05.97 · 35.80 s

Verdict, in the five capacities, each with its moment as Zhefan's record has it. P A, Plausibility Auditing: the Assignment Nine playtest, where every test passed and play found the gaps; the chase and the run cycle answered it. P F, Problem Formulation: the great wolf's rules, R one to R eight, written before any code; and the save rules, before the save code. T O, Tool Orchestration: the order of the runs, each starting from the handoff and rerunning every suite, from run one to run six. I J, Interpretive Judgment: the rock as a hiding place, defence only. E I, Executive Integration: the HD-2D cave, kept as the game's identity.

## B28 · HANDOFF · 10:41.77 · 20.70 s

Your turn. Here is a bounded prompt. Please use Walker to revise one design hypothesis in my GDD: G three, tension at the great wolf's entrance, is implemented but no person has judged it. Rewrite it as one claim a playtest could reject, name what a tester must see or say, and write that play check. Do not change the game. The experiment is the check, run with one player who has never seen it. Liam, in for Bear.

## B29 · OUTRO · 11:02.47 · 5.23 s

The Little Flame Witch: Why It Is Built This Way. At Nik Bear Brown.
