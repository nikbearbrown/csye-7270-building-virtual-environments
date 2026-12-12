# SCRIPT — A Behaviour Tree for the Great Wolf

Narration as voiced (Kokoro `am_onyx`, Liam in for Bear), beat by beat, with its start time in the film. Written by Claude Code (agent) from the records listed in FACTCHECK.md; Zhefan has not edited it. Durations are the measured narration lengths, rounded up to whole frames at 30 fps.

## B00 · ASK · 0:00.00 · 16.17 s

Merhaba, this is Liam, in for Bear. Today, a student build: Zhefan's Assignment Nine, a boss for a Godot platformer whose whole brain is a behaviour tree. The prompt on screen is an illustrative reconstruction of a Walker ask, not a transcript. The real starting point was Zhefan's change brief.

## B01 · BLUF · 0:16.17 · 22.70 s

What was built. One boss room, in two scenarios: a flat floor, and the same floor with a rock that blocks sight. The great wolf does not run a switch over states, like the small wolves of the earlier levels. It runs a tree, written from scratch in G D Script, because Godot has none built in. Around it: a debug view, rules tests, and a three-exercise tutorial. Its limits: the wolves still slide on one run frame, and the far side of the room is still too safe.

## B02 · EXPLAIN · 0:38.87 · 22.70 s

A behaviour tree is a tree of small nodes, ticked from the root, here once per physics tick, sixty times a second. Leaves do the work: conditions ask a question about the world, and actions command the wolf. Composite nodes decide who runs. A Selector tries its children in priority order. A Sequence runs its children in order. This is the great wolf's real tree, from great wolf tree dot G D: die, then stagger, then attack, then the two chases, then patrol.

## B03 · EXPLAIN · 1:01.57 · 19.57 s

Every node answers with one of three results. SUCCESS: done, and the parent may move on. FAILURE: no, and the parent stops, or tries its next option. RUNNING: not finished, tick me again next frame. The wolf's wind-up answers RUNNING for forty-five ticks. RUNNING is where people go wrong. Treat it like SUCCESS and the wind-up is skipped. Forget which child was running, and it starts over.

## B04 · EXPLAIN · 1:21.13 · 18.27 s

Why would a game use one? What follows is Zhefan's reading, not a claim about any commercial game's AI. Priority becomes order: the stagger sits above the attack, so it wins without a special case. A new behaviour is a new branch: the chase came in after a playtest as two new branches. And the active path can be printed, which is all the debug view does.

## B05 · EXPLAIN · 1:39.40 · 20.73 s

The tutorial's learner: a Godot programmer who writes G D Script and has used signals and physics process, who has played bosses that wind up before they hit, but has never written game AI. Four objectives. One, write a Sequence. Two, write a Selector. Three, write a condition leaf that only reads. Each of those has a check. Four, explain why an interrupt has to reset a running branch. No check can show that one; only a learner can.

## B06 · SHOW · 2:00.13 · 28.40 s

Everything that follows is real captured play with scripted input, not a human playtest. A driver sends key presses, mouse moves and clicks through Godot's normal input path, on an isolated copy of the revision on screen. Movie Maker records every frame of the game's six-forty by three-sixty canvas, scaled six times, nearest neighbour, to four K. Each take logs its inputs and the wolf's state on every tick, and fails itself if the run of states is wrong. Game audio is muted.

## B07 · SHOW · 2:28.53 · 19.57 s

Scenario two first. This is a held frame. The player is behind the rock, and the debug view is on. Above the wolf: the running leaf, Patrol, and its path from the root. The gold circle is the lunge range, a hundred and sixty pixels. The ray from the wolf's eye to the player is red, because the rock blocks it. So the attack branch's condition fails, and the Selector falls through to Patrol.

## B08 · SHOW · 2:48.10 · 9.23 s

The whole take, in real time: out from behind the rock, a wind-up, a lunge, and a second one. F three went down on tick six. Two lunges, four hearts gone.

## B09 · SHOW · 2:57.33 · 15.23 s

Again, as a labelled replay at an eighth of the speed. The ray turns green as the player clears the rock, inside the circle. On that tick, the leaf becomes Telegraph: path Root, Attack branch, Telegraph. Red warning line, glowing eyes, forty-five ticks. Then Lunge, then Recover.

## B10 · SHOW · 3:12.57 · 13.77 s

Scenario one, flat, and in range from the first tick: in real time, then again at half speed. Red wind-up. One fireball, and a stagger. Then a gold wind-up. The player walks away and jumps, and the lunge misses. Five hearts at the start, five at the end.

## B11 · SHOW · 3:26.33 · 13.80 s

The red one first, at an eighth of the speed. The fireball lands while the wolf is telegraphing. It flashes white, and the leaf jumps to Stagger, under the Stagger branch, on the hit tick. That cycle's lunge never starts. And above the leaf, ARMOURED appears in gold.

## B12 · SHOW · 3:40.13 · 17.30 s

The next wind-up is gold, and gold means it cannot be staggered. A hit would still cost one HP, but the lunge comes after forty-five ticks no matter what. So the player reads the gold and leaves: A is held to walk away, then Space to jump. In the slow replay, the lunge arrives where the player was, and misses. The wolf recovers.

## B13 · SHOW · 3:57.43 · 14.37 s

The playtest problem. Stand far away, four hundred and forty pixels, and cast on every cooldown. In Zhefan's first playtest, the wolf only reacted inside its circle, so this was free damage. Now the first hit starts a chase at once, even without line of sight.

## B14 · SHOW · 4:11.80 · 13.90 s

A slow replay, at a sixth of the speed. On the hit, the leaf goes from Patrol to Chase, under the Hit chase branch. It runs at a hundred and sixty-five pixels a second, into range, and telegraphs. The next fireball lands in that wind-up, and staggers it.

## B15 · SHOW · 4:25.70 · 14.73 s

And this is the gap that stays open. After the stagger comes the gold wind-up, but the player keeps casting, and the tenth hit kills the wolf before its lunge can start. The great wolf falls. A still caster on the far side still wins. It is listed as open, not fixed.

## B16 · SHOW · 4:40.43 · 19.50 s

One more take, for two rules the others miss. The player stands in sight, beyond the circle. The wolf pauses, a seeded random pause, the only randomness in the fight, then chases into range, and telegraphs in red. Replayed at quarter speed: a fireball lands during the lunge. One HP gone, but the lunge does not stop. It runs its twenty-four ticks, and costs the player two hearts.

## B17 · CODE · 4:59.93 · 22.20 s

Now the lines behind that. Sequence underscore tick, from the game's own file. It starts at the running index, not at zero. If a child answers RUNNING, it stores that child's index and answers RUNNING. On FAILURE it resets to zero and fails. If every child succeeds, so does the Sequence. Remembering the running child is the whole trick. Forget it, and every tick starts over at the first child; in this project, that cuts the lunge to a single tick.

## B18 · SHOW · 5:22.13 · 10.03 s

That memory is what you saw. One Sequence holds Telegraph for forty-five ticks, Lunge for twenty-four, and Recover for forty, in order. Labelled replay, at quarter speed.

## B19 · CODE · 5:32.17 · 19.90 s

Selector underscore tick. Every tick, it tries its children in priority order, and answers with the first that does not fail. The rest are not ticked. When a different child answers than last time, it resets the one it left. That reset is objective four. Without it, the stagger interrupts the attack branch, and the next wind-up resumes where the old one stopped: twenty-five ticks instead of forty-five.

## B20 · SHOW · 5:52.07 · 11.17 s

Here, the Stagger branch, higher in the list, answers instead of the attack branch, and the Selector resets the attack branch. So the next wind-up starts from tick one, and runs the full forty-five.

## B21 · CODE · 6:03.23 · 17.70 s

Player in range, dot in range, from the exercise three solution; the game's own condition makes the same two tests. Too far: false. Otherwise, it casts a ray from the eye to the player's centre, on the sight mask, and answers true only if the ray hits nothing. It reads the blackboard and makes a query. It never changes the boss.

## B22 · SHOW · 6:20.93 · 10.40 s

Both tests, on screen. Behind the rock, the ray is red, and the answer is false. Out in the open, inside the circle, the ray is green, the answer is true, and the wolf telegraphs.

## B23 · CODE · 6:31.33 · 16.37 s

The armour flag, in the wolf's state entry. Entering Stagger sets armoured. The armoured cycle's Lunge marks it, and leaving that cycle's Recover clears it. While armoured, Telegraph plays the gold clip. And in the tree, Hit while telegraphing ignores hits while armoured. So you interrupt once, and then you have to dodge.

## B24 · SHOW · 6:47.70 · 11.33 s

The flag, in the take, at quarter speed. ARMOURED, in gold, through the gold wind-up, the lunge and the recovery. When Recover ends, the label goes, and the next wind-up, at the very end, is red again.

## B25 · TRY · 6:59.03 · 19.63 s

Your try. Exercise one, from the starter. Its Sequence is a stub that answers SUCCESS without ticking a child. From the assignment nine folder, run the exercise one check against the starter. This is the real output. The boss stays idle for two hundred and twenty ticks. Three of four checks fail, and the sentence tells you what is missing: tick the children in order, the condition first, then Telegraph.

## B26 · TRY · 7:18.67 · 9.80 s

The fix is the Sequence you saw earlier, written into the starter's file: a running index, the loop, RUNNING remembered, FAILURE resetting to zero, and reset clearing the index too.

## B27 · TRY · 7:28.47 · 9.53 s

Run the same check again. Telegraph at tick forty-five, for forty-five ticks, then Lunge for twenty-four, then Recover for forty. Four checks, zero failures.

## B28 · TRY · 7:38.00 · 18.53 s

Then the challenge, which you can try from the repository: section six of the tutorial. Write your own Selector without the reset; it passes all three checks. Hit the boss in its wind-up, and count the next one: it is short, by exactly the ticks the first one ran. Add the reset, try again, and explain in one sentence what changed. There is no check for that sentence.

## B29 · CLOSE · 7:56.53 · 30.03 s

What the checks prove. The rules, R one to R eight: thirty-six assertions, passing at thirty, sixty and a hundred forty-four frames per second. Six mutations, each caught. Each exercise check fails the starter on an assertion, and passes the solution. And a cost of thirty to thirty-two microseconds per agent, against a fifty microsecond budget. What they do not prove: that the wind-up reads at normal speed; that the fight is fair; that a learner can explain the reset; or the cost after the chase and the armour, which was not measured again.

## B30 · CLOSE · 8:26.57 · 20.60 s

The tryout. Zhefan's roommate, who programs but is not in this course, did exercise one from the tutorial alone. Passed, in about thirty minutes, with no help. Three changes came out of it: a confusing sentence in section three, rewritten; a before and after example for the Godot path in the test script; and a new part on reading a check's output. The sentence is the hint; the braces are what the check observed.

## B31 · CLOSE · 8:47.17 · 10.67 s

One next step, for the final project. A run cycle for both wolves, so they stop sliding on one frame. And the far-side balance, so a still caster cannot win from across the room.

## B32 · CLOSE · 8:57.83 · 30.40 s

Who did what. Zhefan chose the technique, the boss, its numbers and the scenarios; played it twice and made both revisions, the chase and the armour; explained the ideas for the tutorial; ran the tryout; and judged how it reads. Claude dot A I drafted the brief and the objectives, which Zhefan accepted, translated the tutorial explanations, and wrote up the records from Zhefan's notes. Claude Code wrote the tree, the boss, the debug view, the tests, the exercises, the reports, and this film. The revision shown is three five b d nine eight zero seven.

## B33 · VERDICT · 9:28.23 · 21.53 s

Verdict. Observed working, in real takes: the debug view's leaf, circle and ray; the red wind-up and its stagger; the gold wind-up and a jump away; the chase after a far hit, and on sight; and a hit that does not cancel a lunge. All checked headless, at three frame rates. Open: a still caster on the far side still wins; the wolves slide on one frame; and the cost was not measured again. Readability and fun are Zhefan's call, not a test's.

## B34 · HANDOFF · 9:49.77 · 26.70 s

Your turn. Here is a prompt to paste once you have the repository. I wrote my own Selector for exercise two in teach slash starter. Do not fix it. Walk me through the challenge in section six of the tutorial: hit the boss during its wind-up, count the next wind-up in ticks, then let me add the reset myself, and check my one-sentence explanation. The experiment is the count. If the second wind-up is short, you have seen the bug that objective four is about. Liam, in for Bear.

## B35 · OUTRO · 10:16.47 · 7.00 s

(silent: audio_policy silence. The stock jingle folder svg/claude/mp3/ is not in this toolkit checkout, so the card has no jingle; see CHECKS-REPORT.md)

Total: 10 min 23.47 s (623.467 s), 36 beats.
