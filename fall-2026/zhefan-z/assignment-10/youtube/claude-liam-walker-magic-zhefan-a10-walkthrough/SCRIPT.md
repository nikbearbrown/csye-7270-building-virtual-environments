# SCRIPT — The Little Flame Witch, Played From Launch

Narration as voiced (Kokoro `am_onyx`, Liam in for Bear, the A9 voice), beat by beat, with its start time in the film. Written by Claude Code (agent) from the records listed in FACTCHECK.md; Zhefan has not edited it. Lengths are each beat's narration rounded up to whole frames at 30 fps, as the toolkit's compile.py cuts them.

## B00 · ASK · 0:00.00 · 15.97 s

Hej, this is Liam, in for Bear. Today, a finished student game: Zhefan's Assignment Ten, The Little Flame Witch, played from launch to quit. The prompt on screen is an illustrative reconstruction of a Walker ask, not a transcript. The real starting point was Zhefan's change brief, and its six revisions.

## B01 · BLUF · 0:15.97 · 26.90 s

What was built. Two rooms of a 2D platformer: level one, with a pit and a small wolf, and the great wolf's room. Behind both, a real 3D cave, rendered as a backdrop; the play itself stays 2D. Around them: a title screen, a pause menu, three story scenes, a saved best time, a 3D Gallery, and a Windows export. Its limits: two rooms, not the two or three cave levels the pitch named; no heal spell and no traps; and the rock stops only the great wolf, not the witch.

## B02 · SHOW · 0:42.87 · 36.57 s

Everything that follows is real captured play with scripted input, not a human playtest. A driver sends keys, mouse moves and clicks through Godot's normal input path, on an isolated copy of revision five seven D F, zero zero six four two, run by Godot four point seven point two, not by the exported program. Movie Maker records every frame of the six-forty by three-sixty canvas, scaled six times, nearest neighbour, to four K. The app data folder points at a scratch folder, so Zhefan's real save is never touched; its ninety-six files hashed the same after the captures. Game audio is muted, except in one labelled beat.

## B03 · SHOW · 1:19.43 · 16.53 s

Launch. The title screen is the main scene. Focus lands on Start as it opens, so the keyboard works at once: Down moves it to 3D Gallery, Up brings it back, Enter starts. No best time is shown yet; the driver deleted the scratch save first. The portrait is generated art, and the credit line says so.

## B04 · SHOW · 1:35.97 · 12.97 s

The opening scene. Two lines from the witch, with her generated portrait in a dialogue box: paw prints in the frost, and a warm light, far below; whoever lit it, she wants to meet them. Any key advances; Escape skips, as a later launch shows.

## B05 · SHOW · 1:48.93 · 12.00 s

Level one. The hearts are her five HP. The line at the bottom lists the controls. The two small bars above her head are the fireball and the dash cooldowns; each fills as it recovers, and glows when it is ready.

## B06 · SHOW · 2:00.93 · 13.80 s

Escape opens the pause menu, and play stops. Focus lands on Resume, so the keyboard works at once; the arrow keys walk it to Restart and Title, and back. Enter on Resume returns to the game. Restart, Title and Quit are not pressed in this take.

## B07 · SHOW · 2:14.73 · 20.47 s

Every earlier layer is here, in context. The cave behind her is a real 3D scene, drawn behind the 2D play: the Assignment Three crystal and chest stand in it, with a cold light, warm torches, fog and depth of field, and a camera that follows her for parallax. Her run is a four-frame cycle in an AnimationPlayer, wired to the run state. The sprites are generated art, from Assignment Two.

## B08 · SHOW · 2:35.20 · 20.50 s

Now eight and a half seconds of the game's own sound, and no voice: the jump over the pit, the casts, the small wolf going down, and the exit. The music and effects are generated, from Assignment Two.

## B09 · SHOW · 2:55.70 · 13.93 s

The hit again, at a sixth of the speed. A click casts toward the mouse. The fireball's trail and its burst on impact are the particle effects from Assignment Six. The small wolf flashes white on the hit, a shader uniform its own script drives, and goes down.

## B10 · SHOW · 3:09.63 · 15.83 s

Cleared. Enter takes her to the great wolf's room, and before anything else a tips card opens: Shift dashes, and she cannot be hurt while dashing; hit the wolf during its red warning to interrupt it; gold means armoured, so dodge instead. While the card is open, the tree does not tick; a test checks that.

## B11 · SHOW · 3:25.47 · 9.13 s

Then the before scene, two generated portraits. The great wolf, snarling: Turn back, little flame. This cave is mine. The witch: Not until I see what you are guarding.

## B12 · SHOW · 3:34.60 · 19.20 s

A failure first, on purpose. She walks right, past the rock, toward the wolf. The moment it can see her she is already in range, so it winds up at once, and she walks on into the lunge: five hearts, then three, then one. The red tint on her is the hurt shader, from Assignment Five. Out of HP, and the room reloads itself: a fresh tree, full hearts, and no tips card the second time.

## B13 · SHOW · 3:53.80 · 16.97 s

The second try is played to win. F3 turns on the debug view: the running leaf and its path from the root, the gold circle of the lunge range, and the sight ray. A red wind-up. A fireball lands during it, the wolf staggers, and INTERRUPT floats up. In this room her fireball interval is doubled, to point seven seconds.

## B14 · SHOW · 4:10.77 · 18.20 s

Then a gold wind-up. Gold means armoured: her hit costs it HP but does not stagger it, and ARMOURED floats up. She backs away behind the rock. She is drawn behind it, and the rock turns half transparent so she stays visible. A cast she made at the rock's edge still lands. The lunge stops at the rock, which blocks the great wolf's body, and she is not touched.

## B15 · SHOW · 4:28.97 · 17.27 s

The next gold wind-up, she dashes through it. Forty-two ticks in, she steps toward the wolf; on tick forty-three she presses Shift. Six ticks at six hundred pixels a second, sixty pixels, through the wolf as its lunge begins. She cannot be hurt while dashing: five hearts, still. The dash bar empties, and refills over two seconds.

## B16 · SHOW · 4:46.23 · 14.93 s

Red again, interrupted; gold again, a last fireball, and the great wolf falls. The fight took ten point one three seconds, six hundred and eight physics ticks, counted from the room's restart; the failed try is not in it. The HUD shows the time, the best time, and NEW BEST.

## B17 · SHOW · 5:01.17 · 15.67 s

The after scene. The wolf, calm: Your fire burns brighter than my teeth. Go on. The witch: Thank you. I will keep it burning. Then the end screen: the fight's time, the best time, NEW BEST, and focus on Back to title. The save file in the scratch folder now reads version one, best ticks six hundred and eight.

## B18 · SHOW · 5:16.83 · 8.57 s

Enter returns to the title, which now shows the best time, with focus back on Start. Down, down, Quit, Enter. Goodbye, and the program exits.

## B19 · SHOW · 5:25.40 · 10.60 s

A second launch: a new Godot process, the same scratch folder. The title reads the save before anything else, and shows best time ten point one three seconds. It survived the quit.

## B20 · SHOW · 5:36.00 · 18.67 s

Down to 3D Gallery, and Enter. The Assignment Three props, rock, crystal and chest, in their own 3D room, and the mage as a billboard sprite, now walkable. A line on entry says what this is. Walking right, she stops against the rock's box collider: real 3D collision, the Assignment Four kind. Escape returns to the title, with focus on Start.

## B21 · SHOW · 5:54.67 · 12.30 s

A third launch, for the wolf's senses. This time Escape skips each story scene: the opening, then, in the great wolf's room, the tips card and the before scene. Level one is the same route as before, and is cut from this take.

## B22 · SHOW · 6:06.97 · 19.47 s

With F3 on, she waits behind the rock, out of sight, and the leaf reads Patrol. When the wolf is at the far end of its patrol, she steps out, beyond its lunge range. The ray turns green, and the sight branch runs: a short seeded pause, then the chase, at a hundred and sixty-five pixels a second. In range, it winds up; she steps back behind the rock, and the lunge stops at the rock.

## B23 · SHOW · 6:26.43 · 17.97 s

Then the hit chase. She steps out again and hits it, and goes straight back behind the rock. The hit chase branch sits above the sight chase, and it runs on for a hundred and eighty ticks without sight. The wolf reaches the rock and stops there, a hundred pixels from her, inside its lunge range, and never winds up, because it cannot see her. Then it patrols again.

## B24 · SHOW · 6:44.40 · 8.10 s

And the pause menu in the great wolf's room: Escape, focus on Resume; down twice to Title; Enter. Back on the title, focus on Start.

## B25 · CLOSE · 6:52.50 · 30.20 s

What the checks prove. At the start of this run: eighty test runs over forty-six suites, one thousand one hundred and thirty-six assertions, no failures; four audits; the exercise checks as designed; and the real save folder byte-identical. The three takes in this film passed their own checks, with every input and every tick logged. What they do not prove: that it reads at normal speed, or that it is fun or fair. That is Zhefan's eyes. And this film never shows the mute keys, R after a clear, the pause menu's Restart and Quit, or the small wolf's growl cancel.

## B26 · CLOSE · 7:22.70 · 27.40 s

Who did what. Zhefan made every decision in the brief and its six revisions; prompted or picked the generated sprites, portraits, music and sound; playtested, and played the exported program by hand. Claude dot A I drafted the brief's text, the save rules and the test contract, which Zhefan accepted, and wrote up the playtests from Zhefan's words. Claude Code wrote the code, the tests, the export and the reports, built the Assignment Three props in Blender from a plan Zhefan approved, and made this film.

## B27 · VERDICT · 7:50.10 · 28.40 s

Verdict. Observed working, in three scripted launches: the title's focus, the opening, level one, the pause menu, a defeat and a reload, and the fight: interrupt, armour, the rock stopping the lunge, and a dash through it with no damage. The sight chase, the hit chase, and no attack on a player it cannot see. The end screen, quit, and a relaunch where the best time survived. Not shown: the mute keys, R after a clear, two pause buttons, and the growl cancel. Feel and fun are Zhefan's call, and Zhefan played the exported game.

## B28 · HANDOFF · 8:18.50 · 21.50 s

Your turn. Here is a Walker prompt to paste once you have the repository. Play my boss room twice, with the app data folder pointed at a scratch folder: once hiding behind the rock between cooldowns, once with the dash and interrupts. Do not change the game. Report both fight times from the end screen, and which one the save keeps. The experiment is the comparison, and then one more check: hash your real save folder before and after. Liam, in for Bear.

## B29 · OUTRO · 8:40.00 · 4.73 s

The Little Flame Witch, Played From Launch. At Nik Bear Brown.
