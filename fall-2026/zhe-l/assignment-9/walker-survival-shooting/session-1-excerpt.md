# A9 Step 1: agent session excerpt (prompt-1)

This is an English excerpt of the separate Claude Code session (Claude Opus 5.5, Claude Code desktop app) that revised `CLAUDE.md` from `prompt-1.txt` on 2026-12-16 (times UTC).
The raw record (JSON Lines, 361 rows) is kept on my machine and not uploaded: the session automatically loaded my working folder's own instructions and memory, which are in Chinese and contain local paths and personal details.
Everything below comes from that record in order. Tool calls are given as they were run, with local paths replaced by `<course-repo>` (my clone of this repository), `<working-folder>` (my Chinese working folder) and `<projects>`; tool results are summarized in one line. In the agent's last scan command the Chinese-character range it typed as literal characters is shown as `\u` escapes.
Text that was in Chinese is translated and marked **[translated from Chinese]**. The two full `CLAUDE.md` texts the agent wrote are not repeated: the second one is the committed draft.

## How the session ran

- I opened the session in my working folder, not in this repository folder, so it started with my working folder's instructions loaded. I pasted `prompt-1.txt` at 10:03, before this repository had the A9 start point (only `CHANGE-BRIEF.md` was here).
- The agent noticed the mismatch, asked me where to write (10:04) and waited. I committed the start point (4c23c9e8, 10:28) and answered at 10:29.
- I then interrupted it and pasted the same prompt again (10:29); from there on it read and wrote only in this repository folder.
- Its first write failed (the tool requires reading a file before overwriting it); it read the file, checked three log line numbers and wrote again (10:33). That second write is the draft committed unedited.
- It changed no other file and committed nothing. After its summary I asked it to answer in Chinese; it repeated the same summary in Chinese.

## Transcript

**10:03:32 Me:** pasted the full text of `prompt-1.txt` (first time).

**10:03:40 Agent, task list:** "First confirm which repository folder this prompt means, then read the files and rewrite CLAUDE.md." **[translated from Chinese]** Steps: Locate repo with godot/ and teach/; Read listed files; Rewrite CLAUDE.md under 120 lines; Verify line count and references.

**10:03:42 Agent ran** (List working folder and course A9 folder):

```bash
cd <working-folder>; ls; echo ---; ls -d godot teach scripts logs 2>&1; echo ---; A9=<course-repo>/fall-2026/zhe-l/assignment-9; ls $A9 $A9/walker-survival-shooting 2>&1
```
Result: 566 characters, first line `AGENTS.md`.

**10:03:46 Agent ran** (Search for teach and patrol_drone folders):

```bash
cd <projects>; ls; find . -maxdepth 4 -type d -name teach 2>/dev/null | grep -v node_modules | head; find <working-folder> -maxdepth 3 -type d \( -name teach -o -name patrol_drone -o -name drone_test \) 2>/dev/null; ls <working-folder>/submission-a9
```
Result: 456 characters, first line `CSYE_7270`.

**10:03:52 Agent ran** (Inspect teach folder, run-test script, logs):

```bash
cd <working-folder>; ls submission-a9/teach submission-a9/teach/* 2>&1 | head -40; echo ---; grep -n GODOT_PROJECT scripts/run-test.sh | head; ls logs; wc -l CLAUDE.md AGENTS.md; cd <course-repo> && git log --oneline -3 -- fall-2026/zhe-l/assignment-9
```
Result: 2273 characters, first line `submission-a9/teach/README.md`.

**10:04:03 Agent asked me** **[translated from Chinese]**:

> This prompt describes the course repo's layout (godot/, teach/starter/, teach/solution/, CLAUDE.md at the root), but the course repo's assignment-9/walker-survival-shooting/ has only CHANGE-BRIEF.md so far: no Godot project, teach/, scripts/ or logs/. In the working folder the matching folders are project-survival-shooting/ and submission-a9/teach/, and the CLAUDE.md at the working folder's root is your main project instructions (119 lines); rewriting it as the prompt says would replace all of it. What should I do?
>
> - **Write to submission-a9/CLAUDE.md**: Read the files in the working folder (godot/ = project-survival-shooting/, teach/ = submission-a9/teach/), write the new file to submission-a9/CLAUDE.md and leave the main CLAUDE.md alone; paths in the text follow the course repo (godot/..., teach/...), translated and moved at upload.
> - **Stop first, I will run it myself**: I write nothing. You first translate and upload the Godot project, teach/, scripts/ and logs/ to the course repo, then run this prompt in a new session there (as in A5/A6; the prompt is recorded exactly).
> - **Edit the empty CLAUDE.md in the course repo**: Create CLAUDE.md in the course repo's assignment-9/walker-survival-shooting/, read the facts from the working folder, write paths the course-repo way.

**10:29:31 Me (typed instead of picking an option):** "It is there now, look again." **[translated from Chinese]**

**10:29:34 Agent ran** (Check course repo A9 folder contents now):

```bash
cd <course-repo>; git log --oneline -5 -- fall-2026/zhe-l/assignment-9; git status --short fall-2026/zhe-l/assignment-9 | head; R=fall-2026/zhe-l/assignment-9/walker-survival-shooting; ls $R; ls $R/teach $R/scripts $R/logs 2>&1; wc -l $R/CLAUDE.md $R/AGENTS.md 2>&1
```
Result: 1587 characters, first line `Exit code 1`.

**10:29:37 Me:** interrupted the agent.

**10:29:40 Me:** pasted the full text of `prompt-1.txt` again (identical).

**10:29:45 Agent, task list:** "The course repo's assignment-9 now has the full structure, so I will rewrite CLAUDE.md there as the prompt says." **[translated from Chinese]** Steps: Read listed files in course repo A9; Rewrite CLAUDE.md under 120 lines; Verify line count and references.

**10:29:46 Agent ran** (Read CLAUDE.md and project.godot):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; cat -n CLAUDE.md; ls AGENTS.md README.md 2>&1; echo; cat -n godot/project.godot
```
Result: 23050 characters, first line `1	# CLAUDE.md — Assignment 7 (animation: pixel head in the taskbar + one-handed tablet raise)`.

**10:29:49 Agent ran** (Read the A9 change brief):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; cat -n CHANGE-BRIEF.md
```
Result: 21163 characters, first line `1	# CHANGE-BRIEF — Assignment 9: Teach One Game-AI Technique`.

**10:29:52 Agent ran** (Read run-test.sh and log summaries):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; cat -n scripts/run-test.sh; for f in logs/*.log; do echo "== $f ($(wc -l <$f) lines)"; head -1 $f; grep -c '^PASS\|PASS' $f; tail -3 $f; done
```
Result: 11711 characters, first line `1	#!/usr/bin/env bash`.

**10:29:59 Agent ran** (Find summary and error lines in logs):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/logs; for f in *.log; do echo "== $f"; grep -nE "ALL PASS|passed,|: [0-9]+ PASS|failure|ERROR|FAIL " $f | grep -v "^\s*$" | head -14; echo "PASSlines: $(grep -cE '^\s*PASS' $f)"; done; echo; sed -n 1,66p godot_test_drone_brain_60fps.log | tail -20; grep -n "physics\|ticks" *.log | head
```
Result: 6960 characters, first line `== godot_a3_asset_check_60fps.log`.

**10:30:06 Agent ran** (List drone files, tests, teach README):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; find godot/characters/mechanical/patrol_drone -type f ! -name '*.import' ! -name '*.uid' | xargs wc -l; ls godot/tests godot/maps/drone_test teach/starter/tests teach/solution/tests; cat -n teach/README.md
```
Result: 11518 characters, first line `127 godot/characters/mechanical/patrol_drone/drone_debug_view.gd`.

**10:30:09 Agent:**

> I'm reading the drone's scripts and the scene now, then I'll diff starter against solution.

**10:30:10 Agent ran** (Read drone scene and body script):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot/characters/mechanical/patrol_drone; cat -n patrol_drone.tscn; cat -n patrol_drone.gd
```
Result: 24666 characters, first line `1	[gd_scene format=3]`.

**10:30:13 Agent ran** (Read the drone brain script):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot/characters/mechanical/patrol_drone; cat -n patrol_drone_brain.gd
```
Result: 26980 characters, first line `1	# ============================================================`.

**10:30:17 Agent ran** (Read sight calculation, data, intent):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot/characters/mechanical/patrol_drone; cat -n drone_sight.gd drone_sight_data.gd patrol_drone_sight.tres patrol_drone_gun.tres drone_intent.gd
```
Result: 18570 characters, first line `1	# ============================================================`.

**10:30:22 Agent ran** (Read debug view head and grep key class names):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot; sed -n 1,60p characters/mechanical/patrol_drone/drone_debug_view.gd | cat -n; grep -n "ImmediateMesh\|toggle_debug_view\|AudioStreamPlayer3D\|RandomNumberGenerator\|parse_input_event" -r characters world maps tests --include=*.gd --include=*.tscn | head -40
```
Result: 8174 characters, first line `1	# ============================================================`.

**10:30:31 Agent ran** (Locate debug toggle and humanoid hooks):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot; grep -n "TOGGLE_ACTION\|func _" characters/mechanical/patrol_drone/drone_debug_view.gd; grep -n "class_name\|extends\|NOISE\|signal \|func _make_noise\|func get_sight_points\|func get_movement\|enum Movement\|footstep\|SightPoint\|func apply_intent\|func _physics_process" characters/human/humanoid/humanoid.gd | head -40
```
Result: 2571 characters, first line `16:const TOGGLE_ACTION := &"toggle_debug_view"  # The input action that opens and closes the debug view (bound to F3 in the project settings)`.

**10:30:33 Agent ran** (Locate player brain and lights hooks):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot; grep -n "class_name\|PLAYER_GROUP\|add_to_group\|func _physics_process\|apply_intent\|process_physics_priority" characters/human/player/player_controller.gd | head; grep -n "class_name\|func is_lights_on\|signal\|group" world/lights/ceiling_lights.gd
```
Result: 1340 characters, first line `4:class_name PlayerController  # Global class name: the player brain`.

**10:30:35 Agent:**

> Now the test map and the starter/solution diff.

**10:30:37 Agent ran** (Scan test map nodes):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; M=godot/maps/drone_test/drone_test_layout.tscn; wc -l $M; grep -n "^\[node\|patrol_drone.tscn\|player.tscn\|ceiling_lights\|light_switch\|patrol_route\|ceiling_lights =\|ambient_light_energy" $M | grep -v "parent=\"Layout\|parent=\"Geometry" | head -60
```
Result: 6346 characters, first line `3305 godot/maps/drone_test/drone_test_layout.tscn`.

**10:30:41 Agent ran** (List top-level test map nodes and drone/player instances):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; M=godot/maps/drone_test/drone_test_layout.tscn; grep -n '^\[node' $M | grep -v 'Sleeper\|parent="Visual\|parent="Collision' | head -60; grep -n "instance=ExtResource(\"patrol_drone_scene\")\|instance=ExtResource(\"player_scene\")" -A8 $M | head -40
```
Result: 7510 characters, first line `620:[node name="DroneTestLayout" type="Node3D" unique_id=68113226]`.

**10:30:45 Agent ran** (Diff starter, solution and game folders):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; diff -rq teach/starter teach/solution -x .godot; echo ---; diff -rq godot teach/solution -x .godot | head -20; echo ---; diff -rq godot teach/starter -x .godot | head -20
```
Result: 5137 characters, first line `Files teach/starter/characters/mechanical/patrol_drone/drone_sight.gd and teach/solution/characters/mechanical/patrol_drone/drone_sight.gd differ`.

**10:30:51 Agent ran** (Show starter vs solution diffs):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; git ls-files teach/starter | grep -c translation$; git check-ignore -v teach/starter/localization/ui_text.en.translation; cd teach; for f in characters/mechanical/patrol_drone/drone_sight.gd characters/mechanical/patrol_drone/patrol_drone_brain.gd characters/mechanical/patrol_drone/patrol_drone_sight.tres project.godot tests/test_drone_brain.gd; do echo "=== $f"; diff starter/$f solution/$f; done
```
Result: 10040 characters, first line `Exit code 1`.

**10:30:56 Agent ran** (Diff ignoring line endings):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/teach; for f in characters/mechanical/patrol_drone/patrol_drone_brain.gd characters/mechanical/patrol_drone/patrol_drone_sight.tres project.godot tests/test_drone_brain.gd; do echo "=== $f"; diff --strip-trailing-cr starter/$f solution/$f; done; file starter/characters/mechanical/patrol_drone/patrol_drone_brain.gd solution/characters/mechanical/patrol_drone/patrol_drone_brain.gd
```
Result: 3783 characters, first line `=== characters/mechanical/patrol_drone/patrol_drone_brain.gd`.

**10:31:03 Agent ran** (Diff game drone files against solution):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; for f in characters/mechanical/patrol_drone/drone_gun_visual.gd characters/mechanical/patrol_drone/patrol_drone.tscn characters/mechanical/patrol_drone/patrol_drone_gun.tres; do echo "=== $f"; diff --strip-trailing-cr godot/$f teach/solution/$f | head -20; done; diff --strip-trailing-cr godot/characters/mechanical/patrol_drone/drone_sight.gd teach/solution/characters/mechanical/patrol_drone/drone_sight.gd && echo sight-same; diff --strip-trailing-cr godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd teach/solution/characters/mechanical/patrol_drone/patrol_drone_brain.gd && echo brain-same; diff -q godot/tests/test_drone_brain.gd teach/starter/tests/test_drone_brain.gd && echo test-game=starter
```
Result: 4593 characters, first line `=== characters/mechanical/patrol_drone/drone_gun_visual.gd`.

**10:31:07 Agent:**

> Nearly done reading: checking which scenes the tests load, then I'll write the file.

**10:31:09 Agent ran** (Check test scene loading and input injection):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; grep -n "load(\|preload(\|\.tscn" godot/tests/test_drone_brain.gd godot/tests/cost_drone_brains.gd teach/solution/tests/check_e*.gd | head -20; grep -n "parse_input_event\|apply_intent\|set_physics_process\|CharacterIntent" godot/tests/test_drone_brain.gd teach/solution/tests/check_e1*.gd | head -10; sed -n 1,20p teach/solution/tests/check_e1_suspicious_to_patrol.gd
```
Result: 5674 characters, first line `godot/tests/test_drone_brain.gd:6:## Every case reloads the real test map drone_test_layout.tscn (the real drone, the real player-character body, the real colum`.

**10:31:33 Agent ran** (Confirm priorities, humanoid sight points, map nodes):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot; grep -n "process_physics_priority" -r characters/human maps/drone_test | head; grep -n "is_action_just_pressed\|_unhandled_input" characters/human/player/player_controller.gd | head -3; sed -n 28,36p characters/human/humanoid/humanoid.gd; sed -n 242,262p characters/human/humanoid/humanoid.gd; sed -n 3034,3036p maps/drone_test/drone_test_layout.tscn; sed -n 3049,3052p maps/drone_test/drone_test_layout.tscn; sed -n 3272,3290p maps/drone_test/drone_test_layout.tscn
```
Result: 4087 characters, first line `77:## Called by Godot: runs first for every input event (keyboard, mouse), earlier than the UI and earlier than every node's _unhandled_input().`.

**10:31:38 Agent ran** (Locate sight points export):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting/godot; grep -n "sight_points" characters/human/humanoid/humanoid.gd characters/human/humanoid/humanoid.tscn | head -5; grep -n "func _physics_process\|_body.apply_intent" characters/human/player/player_controller.gd; grep -n "CeilingLights\|is_lights_on" world/lights/ceiling_lights.gd | sed -n 1,4p
```
Result: 939 characters, first line `characters/human/humanoid/humanoid.gd:53:## Every enemy casts a ray from its own eyes to these points; unblocked points / 9 = the exposed fraction. Enemies read`.

**10:31:42 Agent, task list:** next step.

**10:32:35 Agent wrote** `CLAUDE.md` (97 lines). Result: refused: "<tool_use_error>File has not been read yet. Read it first before writing to it.</tool_use_error>"

**10:32:38 Agent read** the first 3 lines of `CLAUDE.md`.

**10:32:43 Agent ran** (Get spread log line numbers):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; grep -n "R9 the same seed\|R9 head hit\|R9 shooter running" logs/godot_test_drone_brain_60fps.log
```
Result: 298 characters, first line `51:  PASS  R9 the same seed run twice: the impact points of all 30 rounds are exactly the same`.

**10:32:46 Agent:**

> Writing the new CLAUDE.md now.

**10:33:30 Agent wrote** `CLAUDE.md` (97 lines). Result: written.

**10:33:33 Agent, task list:** next step.

**10:33:34 Agent ran** (Check line count, CJK, git status):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; wc -l CLAUDE.md; head -1 CLAUDE.md; grep -nP '[\x{4E00}-\x{9FFF}\x{3000}-\x{303F}\x{FF00}-\x{FFEF}]' CLAUDE.md || echo no-CJK; git status --short . | head
```
Result: 247 characters, first line `97 CLAUDE.md`.

**10:33:38 Agent ran** (Scan CLAUDE.md for CJK characters):

```bash
cd <course-repo>/fall-2026/zhe-l/assignment-9/walker-survival-shooting; python -I -c "import re,sys;t=open(sys.argv[1],encoding='utf-8').read();print(len(re.findall('[\u4e00-\u9fff\u3000-\u303f\uff00-\uffef]',t)))" CLAUDE.md
```
Result: 66 characters, first line `0`.

**10:33:41 Agent, closing status:** "The course repo's assignment-9 CLAUDE.md is rewritten for the drone state-machine brain: 97 lines, every fact has a file and line, and it has no Chinese. I changed no other file and ran nothing that writes files. I have not committed it."

**10:33:51 Agent:**

> CLAUDE.md is finished. The file is `fall-2026/zhe-l/assignment-9/walker-survival-shooting/CLAUDE.md` in the course repo. It is 97 lines, under the 120 limit, and has no Chinese. I left your main CLAUDE.md in the working folder untouched. I changed no other file, ran nothing that writes files, and committed nothing.
>
> **What's in it:**
> - **First line:** this folder has no AGENTS.md, so there is no `@AGENTS.md` line.
> - **Project context:**
>   - Engine: Godot 4.7.2, Forward+, physics at 60 ticks/s.
>   - Scene: the drone works in `drone_test_layout.tscn`.
>   - Drone nodes: the body is `PatrolDrone`, the brain is `Brain` with priority 1, the sight calculation is `DroneSight.calculate()`, and the debug view is `Visual/DebugView`.
>   - Brain to body: `_physics_process()` → `apply_intent()` every physics frame.
>   - Debug view: toggled with `toggle_debug_view` on F3.
>   - Starter vs solution: only the E1 blank, the E2 blank, the `lit_run` cell (32 → 40), the project name, and `test_drone_brain.gd` differ.
>   - Checks: 18 `run-test.sh` commands across the three projects, each with its count from `logs/`.
> - **Current change:** `@CHANGE-BRIEF.md`.
> - **Ownership:** the shader rule is kept, and it now also covers the shader copies in teach. `teach/TUTORIAL.md` and the learning objectives are yours. The starter blanks stay blank.
> - **Godot 4 names:** each name points to the file and line where it is used.
> - **Out of scope:** matches the brief's Boundaries section.
> - **Unconfirmed:** what I could not confirm from the files.
>
> **Things you should look at (in the Unconfirmed section):**
> 1. **The code does two things the brief doesn't say:**
>    - During patrol, the drone stops at every point and looks around for 3 seconds. Rule R1 doesn't mention this.
>    - The gun's spread uses a random number generator with a fixed seed (7270). The brief says "no random numbers". The state machine itself really uses none, but the brief's Revisions section is still empty.
> 2. `logs/godot_test_drone_brain_60fps.log` has an `ERROR: 2 resources still in use at exit` line after the summary. `run-test.sh` does not count it as a failure.
> 3. The solution's `patrol_drone_brain.gd` has CRLF line endings and the starter's has LF, so a plain diff shows the whole file as different.
>
> One more thing I noticed while reading, not written into CLAUDE.md: some files in the course repo's `godot/tests/` still have Chinese comments, for example `test_locke_math.gd` line 74. `teach/README.md` says the teach copies keep their Chinese on purpose, but this is the `godot/` folder too. Please check it against the course repo's no-Chinese rule.

**10:33:58 Me:** "Answer in Chinese." **[translated from Chinese]**

**10:34:10 Agent:** (the same summary as above, repeated in Chinese at my request; not reproduced)
