# FRICTIONAL — Professor Bear's course log

## Executive summary

**What this is.** The honest process log for the work in this folder, written the way the course asks students to write theirs: what was tried, what went wrong, what changed, and who did what, the human or the AI.

**What it records so far.** Everything I said on 2026-09-25 about CSYE 7270 outside my own assignment work: writing Assignment 2, putting the course on GitHub, and setting up a folder for everyone in the class. On 2026-09-27 I asked for the companion-book chapters to be adapted to Godot. My Assignment 2 example has its own log: [Assignment 2](assignment-2/FRICTIONAL.md).

Everything I say in a session is recorded here or in the matching assignment's log. Pushes are listed at the bottom of each log.

---

## Entries

### 2026-09-25 — Setting up the example folder

- **Date and what I was working on:** 2026-09-25. Creating my own example folder in the CSYE 7270 repository, matching the one in the INFO 7375 repository.
- **I tried / expected:** A folder under `fall-2026/` named with the `first-name-last-initial` convention used in INFO 7375, with a README, a CLAUDE.md, and this log.
- **What happened:** My first request named the INFO 6205 repository by mistake, and Claude Code built the folder there. I caught it before anything was committed, and the INFO 6205 changes were undone. The CSYE 7270 repository had no `fall-2026/` folder yet, so this also creates it with a one-row roster.
- **What I did:** Asked Claude Code to create `fall-2026/nik-bear-brown/` with the same three files as my INFO 7375 folder, adapted to CSYE 7270, and a `fall-2026/README.md` roster with only my folder for now.
- **What Claude or another person contributed:** Claude Code (Opus 5.5) wrote the three files and the roster, adapted from my INFO 7375 folder. I asked for the folder; I have not yet reviewed the wording.
- **What I understand now / still do not understand:** Nothing new yet; this is setup.
- **Evidence and next step:** This commit. Next: my first assignment example.

### 2026-09-25 — What I asked for today: Assignment 2, the course repo, and the class folders

- **Date and what I was working on:** 2026-09-25. Writing Assignment 2 for CSYE 7270, putting the course materials on GitHub, and setting up the class folders.
- **I tried / expected:** My requests, in order, in my words (dictation errors fixed):
  1. "I need an assignment to use generative models to create game art, sound and music … use this as a template; a storyboard and character sheet should be created; a Frictional log of the thinking in the design." (The template was Assignment 1.)
  2. "Push this csye-7270-building-virtual-environments/ to https://github.com/nikbearbrown/csye-7270-building-virtual-environments.git"
  3. "No Canvas export." · "No third-party books."
  4. "Why HTML if on GitHub? Md files."
  5. "No, not Walker Jumpman's art … any art, hopefully for the game they want to build."
  6. "Suggest some poses for the character sheet … a full sheet not required but at least 10 distinct poses."
  7. "Storyboard should be at least 3 views (close-ups etc.) and three angles, and indicating motion on at least 2 frames … their choice, but 16:9 is recommended."
  8. "Create a directory for me like this, just me, nik-bear-brown … in the info-6205 GitHub." Then: "Whoops, wrong repo, this one: nikbearbrown/csye-7270-building-virtual-environments."
  9. "Yes, push, and update FRICTIONAL for my assignment 2." (This granted standing push approval for this folder.)
  10. "Can you hear me speak?"
  11. "These are Frictional notes for Assignment 2 … assignment three will have its own Frictional … its own subfolder; each subfolder, assignment one, two, three, four, has its own FRICTIONAL.md."
  12. "Lower kebab case, first name last initial, and a folder for everyone in the class." (With the Canvas people list pasted.)
  13. "Create an assignment-2 folder in each of those." · "Also put a blank FRICTIONAL.md into all of the assignment two folders."
  14. "Everything I say goes into the FRICTIONAL.md log."
  15. "Push the latest updates to Assignment 2 to GitHub, and then I'll put it in Canvas." (It was already pushed; the Canvas HTML paste was rebuilt from that version and copied to my clipboard.)
  16. "Look at AAX … we created two character sheets for Dorothy … use the riff skill from brutalist.art, and also the video that we created, to show that in spite of creating a character sheet, which looked pretty on model for all the pictures, when we actually tried to render it, the film looked pretty off model. For this assignment it's not to render it yet, just to be aware of that. The assignment is just to make the sheet. Comment on the sheet, whether it looks on model or off model. In the video, riff in a much more succinct way using the Liam persona: show the character sheet, talk about it, riff about it. Then just play the video as is, with the music." Then: "All the other images in the directory are slices I took of the actual video."
     - Claude Code built the film in `youtube/claude-liam-csye-7270-character-sheet-off-model/`: the two sheets judged on model, the film played unedited with its music, then a sheet-versus-film comparison from my slices (face and hair drift, costume holds best), verdict, and a Your Turn prompt. It dropped a claim about the hem getting longer because the frame cut off at the hips. The AAX folder was only read.
  17. "Write a YouTube title, description, keywords, and hashtags." (Saved beside the film as `claude-liam-csye-7270-character-sheet-off-model-youtube.md`; not published.)
- **What happened:**
  - Assignment 2 went through three versions: first tied to Walker Jumpman's art, then retargeted to each student's own game (my correction in 5), then given the 10-pose and storyboard rules (6, 7).
  - The first push excluded the Canvas export and the two third-party books before I said so; my two messages confirmed it. The QC frame sweeps (1.4 GB) were also left out.
  - The generated HTML Canvas pastes had gone to GitHub with the Markdown; I asked why (4), and they were taken off.
  - I named the wrong repository (8). Claude Code built the folder in INFO 6205 first; nothing was committed there, and it was undone.
  - Claude Code can't hear me (10): it only receives text, so dictation reaches it already transcribed.
- **What I did:** Made each request and correction above, and approved the pushes.
- **What Claude or another person contributed:** Claude Code (Opus 5.5) wrote Assignment 2 and each revision, the pose menu and storyboard rules, the `.gitignore`, the class folders and roster, the README and blank log in each `assignment-2` folder, and this entry. Its judgment calls, for me to check: the 60-point split (12 / 14 / 14 / 10 / 10); surnames for two multi-part names from Canvas's sort order (`kiran-r`, `abhinav-g`); leaving out the two Canvas observers with no section; listing me once as `nik-bear-brown`.
- **What I understand now / still do not understand:** Nothing new about the material; this was setup.
- **Evidence and next step:** Commits on `main` from today (the push tables below and in the Assignment 2 log). Next: my own Assignment 2 work (ants, a parasite, a termite).

### 2026-09-27 — Adapting the course chapters to Godot

- **Date and what I was working on:** 2026-09-27. Turning the old Unity/Unreal course (the Spring 2026 Canvas export) into hands-on Godot chapters for CSYE 7270.
- **I tried / expected:** My request, in my words (dictation errors fixed): "This course needs to be adapted for Godot. It is hands on, and needs a chapter and example for doing this with a CLI like Claude Code or Codex, the Walker tool and Godot. Look at the .imscc for what to build. The end of each chapter should have a section of similarities/differences doing the same thing with Unity Engine, and similarities/differences doing the same thing with Unreal Engine. Use the existing Walker Godot builds, or adapt them if useful." I pasted the list of `walker-*` projects with it.
- **What happened:**
  - Claude Code read the Canvas export's modules and assignments. It followed the fifteen-module sequence already in my revised Fall 2026 Word syllabus, which was built from that export, and added a Chapter 0 for the command-line toolchain. It drafted all sixteen chapters in the course repository's `chapters/`, with a worked-example record for each in `examples/`. Every chapter ends with "Doing the same thing in Unity" and "Doing the same thing in Unreal Engine."
  - Every hands-on example was really run with Claude Code and/or Codex on copies of the Walker projects, and then checked with a separate headless Godot command. The agents' mistakes are kept in the record. Examples: in Chapter 0, both agents ran the Pong regression test without `--fixed-fps 60`, saw it fail, and explained the failure wrongly. In Chapter 4, an agent's test still passed after its shield was shortened from 3 s to 0.5 s. In Chapter 15, an agent said no test touched the player's real save file, when two did.
  - Claude Code's usage limit was reached during the day, so Codex finished several examples. The chapters say which tool did which step.
  - A separate session published the `walker-*` repositories on GitHub the same day. The chapters now link them. The Walker `/gdd` skill that Chapter 5 uses is not in the public Walker repository yet.
- **What I did:** Made the request above. I have not yet reviewed the chapters.
- **What Claude or another person contributed:** Claude Code (Opus 5.5) planned the chapters, wrote the writing contract and course map, wrote Chapter 0, and coordinated seven Claude Code sub-agents that wrote Chapters 1–15. Nested Claude Code (Sonnet 4.6) and Codex sessions did the hands-on examples. Judgment calls for me to check: following the syllabus's module order plus a Chapter 0, rather than one chapter per old Canvas module; chapter lengths (about 6,000–15,000 words); and showing the agents' mistakes so prominently.
- **What I understand now / still do not understand:** Not yet recorded; waiting on my review.
- **Evidence and next step:** The chapters, examples and `pantry/chapter-spec.md` are in the course repository but not committed or pushed. They wait for my word. Next: review the chapters, do the human checks each one lists, and decide whether to publish the `/gdd` skill.

### 2026-10-06 — Reworking every module into a full Godot, Walker and Claude Code course

- **Date and what I was working on:** 2026-10-06. Turning the old Spring 2026 Canvas course (the `.imscc`) into a complete new CSYE 7270 course, module by module, built around Godot, Walker and Claude Code.
- **I tried / expected:** My request, in my words (dictation errors fixed): "Look at the Building Virtual Environments course, CSYE 7270. In particular, the Canvas IMSCC file. Also, look at the Walker directory. Walker helps use Claude Code to build game art, to build animations, to build games using Godot. All of the modules need to be reworked to have examples using Godot to do it, and Walker. So, for example, building a game design document, doing animation, doing particle effects, doing whatever with Godot and Claude Code and Walker. Take your time. Build out a full course, step by step, modeled on the old Canvas course, integrated with Walker, Godot and Claude Code." I pasted the path of the `.imscc`, the path of the Walker folder, and a listing of the course folder.
- **What happened:**
  - Claude Code found that most of the base already existed: the sixteen chapters, Module 1, and Assignments 1 and 2. What was missing was Modules 0 and 2–15 as Canvas lecture pages, Assignments 3–10, anything to test understanding, and a way to get it into Canvas.
  - It read the old export's modules, pages, assignments and quizzes. The old course was a skeleton: most pages were short link lists, and only three pages (Game AI, Unity ML-Agents, CgFX) had real teaching text. It kept the skeleton (Lecture, Assignment, Links per module) and replaced the content.
  - It built: 17 lecture pages (Module 14 has a second page for its labs), 16 Helpful-links pages, 16 ungraded practice quizzes (96 questions), Assignments 3–10, a course map, an old-to-new map, and a script that builds an importable Canvas package and per-page HTML pastes. Twelve sub-agents wrote the pages and assignments from the chapters.
  - Then independent sub-agents checked it. Three answered all 96 quiz questions blind and matched the answer key, but they also found the quizzes could be passed by length alone: the correct choice was the longest in 81 of 96 questions. The wrong choices were rewritten (now 17 of 96) and a second blind check matched 96 of 96 again. Other agents checked every number and quotation in the lessons against the chapters (56 fixes) and the assignments against the chapters and the Godot docs (12 fixes), and 230 links were checked live.
  - The checks also found errors in my chapters, which were not edited. The main one: twelve chapters still say a Walker build "is not public" right beside a paragraph saying it is public. The full list is in `STATUS.md`.
  - Things it decided without asking, for me to check: an assignment appears in the first module it covers (and again in the second); every assignment is individual, because the group project has no assignment yet; the Canvas package imports unpublished with no due dates; and Assignment 4 tells students to keep the unreleased `/gdd` skill out of their pushed repositories.
- **What I did:** Made the request above. I have not yet reviewed any of it.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) planned the course, wrote the build contract, the checker, the packager, the course map and the old-to-new map, restructured Module 1's lesson (my 10 September text kept; the original is in `pantry/backups/`), and coordinated sub-agents (Sonnet 5.5 and Opus 5.5) that wrote and checked the modules and assignments. Nothing was run in Godot except one headless test of `walker-2d-bullet-shower`. Not checked by me.
- **What I understand now / still do not understand:** Not yet recorded; waiting on my review. Questions for me are in `STATUS.md`, the biggest being that Assignment 10 is probably too much for its 8 to 10 days.
- **Evidence and next step:** `STATUS.md` ("Canvas course build — 2026-10-06"), `modules/README.md`, `canvas/README.md`, `canvas/OLD-TO-NEW.md`. Everything is in the course repository but not committed or pushed, except this log. The Canvas package has never been imported into a live Canvas. Next: review it, decide the open questions, and push when ready.

### 2026-10-06 — Pushing the course repository so I can read it

- **Date and what I was working on:** 2026-10-06. Getting the rebuilt course, the chapters and the examples onto GitHub so I can read them there.
- **I tried / expected:** My request, in my words: "Push the course repo. I'd like to read it on GitHub."
- **What happened:**
  - Because the repository is public, Claude Code checked what would go up first. It found local file paths in its own build spec and made them repository-relative. Two recorded sessions matched a key pattern; the matches were pieces of base64 text, not keys. One Codex transcript still shows file paths from Blender's own error output, which is how it was recorded. Nothing was over 5 MB.
  - It left one thing out: the build files for my 25 September on-model/off-model riff film (`youtube/claude-liam-csye-7270-character-sheet-off-model/`), because I asked for the course and not that film. It stays on my machine until I say otherwise.
  - The remote had moved while I was away (a student's Assignment 2 pull requests were merged), so my earlier log commit was rebased onto it. Nothing was overwritten.
  - It pushed three commits: the Canvas course (modules, Assignments 3 to 10, build spec, checker, packager), then the chapters and examples, then this log.
  - A second session I started to fix the chapter errors was editing the chapters at the same time. The chapters on GitHub are as they were at the push; its fixes will arrive in a later commit.
- **What I did:** Asked for the push.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) ran the pre-push checks, made the commits and pushed. I have not yet read anything on GitHub.
- **What I understand now / still do not understand:** Not yet recorded; I have not read it.
- **Evidence and next step:** The three commits on `main` from today. Next: read the course on GitHub, then decide the open questions in `STATUS.md`.

### 2026-10-06 — A very basic Blender assignment as Assignment 3

- **Date and what I was working on:** 2026-10-06. Changing the next CSYE 7270 assignment (Assignment 3) into a gentle first Blender assignment.
- **I tried / expected:** My request, in my words (dictation errors fixed): "The next assignment for CSYE 7270 should be a very basic one, using Claude, the Blender MCP and Blender to make a very simple model. The basic idea behind the assignment is just to get familiar with the Blender interface, and how Claude plus the MCP plus Blender can make game assets. The 20% as usual will be awarded for how well it's done, but 80 points for basically building a moderately complex, not too complex, model, because this is their very first time typically using Blender or 3D software. So a 100-point assignment, with the 20-point qualitative score as usual. The basic idea is that they should use Claude, the Blender MCP and Blender to make a game asset or two, let's say three simple 3D assets, and preferably some that they think for their game."
- **What happened:**
  - Claude Code had already written an Assignment 3 on a Blender prop. It was much heavier: colliders, physics layers, and tests that had to catch deliberate breakage. It replaced it with your version and saved the old one in `pantry/backups/` so it can be reused later.
  - The new Assignment 3 is "Your First 3D Game Assets with Claude, the Blender MCP, and Blender": three simple assets for the student's game, built with Claude through the MCP, at least one edit made by hand in Blender's window, six notes on the interface in the student's own words, each asset exported as `.glb` and shown in a small Godot 3D scene. It keeps the 60 / 10 / 10 / 20 split and the required film. Assignment 3 now covers Module 3 only, so Module 4 (collision and physics) has no assignment of its own until Assignment 4.
  - An independent check found that the MCP project had changed nine days after the chapter was written. Version 2.1.1 became 2.1.9, three tools the chapter names were removed, the add-on now starts its server automatically, and the README now leads with a one-line installer. The assignment and Module 3's lesson were corrected. Nobody on the course has run the MCP route, so the assignment tells students that, and lets them fall back to the script route after about two hours.
  - Claude Code settled some things without asking: a ceiling of six shapes and 500 triangles per asset so students' work is comparable; the film is kept because the syllabus requires one per assignment; a student whose honest MCP attempt fails can still earn up to 6 of the 8 process points.
- **What I did:** Made the request above.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) wrote the assignment and updated the lesson, course map and package; an Opus 5.5 sub-agent fact-checked it against the project's live README and the Blender manual and fixed seven errors. Not checked by me.
- **What I understand now / still do not understand:** Not yet recorded; waiting on my review. I still need someone to run the MCP route once before release.
- **Evidence and next step:** `assignments/03-first-3d-assets-with-blender-mcp.md` and the "Canvas course build" section of `STATUS.md`. The new files are in the course repository but not committed or pushed. Next: read the assignment, run the MCP route once, and decide whether it is the right length.

### 2026-10-06 — A film of Assignment 3 (lecture skill, Liam persona)

- **Date and what I was working on:** 2026-10-06. Making a film of the new Assignment 3, "Your First 3D Game Assets with Claude, the Blender MCP, and Blender".
- **I tried / expected:** My request, in my words (dictation errors fixed): "Use the lecture skill, Liam persona, to make a film on this." I pasted the full text of Assignment 3 below it.
- **What happened:**
  - Claude Code read the whole assignment and planned one film in seven acts that follows the assignment's own order: three simple assets, learn Blender's window first, write the brief before you build, connect Claude to Blender, build the assets, export / import / check, ship it and how it is graded. Liam narrates in for me. It is 80 beats and 13 minutes 21 seconds, and it is now built as a 4K master that passes every machine check (visual QC, type check, bookend check). I have not watched it.
  - A sub-agent ran the real tools to get pictures that are not drawings: it built the crate, the lantern and the coin with a Blender script, captured the real Blender window, and ran a headless check in Godot on them. The three assets measure 60, 202 and 180 triangles, under the 500 limit.
  - That evidence caught four things the assignment and my first narration got wrong. A crate whose origin is in the middle sinks half its height at floor level, and a crate lifted by exactly that amount sits, so the floor-gap check passes it and only an origin check catches it. The installer in the MCP project's README lets you pick which client to set up; it does not set up every client. The next version after 2.1.1 came three days later, not nine; 2.1.9 came nine days later. Blender's factory settings keep one backup, `.blend1`. The narration is corrected; the installer wording in the assignment is corrected too.
  - The film cannot show the MCP route running, because nobody on the course has run it. Those steps are shown as the typed commands, labelled "documented, not run". The assets in the film come from the script route, and the film says so.
- **What I did:** Made the request above.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) planned the acts and wrote the narration; Opus 5.5 sub-agents built the pictures, one act each, and fixed the six pictures the type check rejected. Nothing is published, and nothing will be without my word. The film folder is on my machine only; it is not committed or pushed.
- **What I understand now / still do not understand:** Not yet recorded; I have not watched it. I still need someone to run the MCP route once before release.
- **Evidence and next step:** `youtube/claude-liam-lecture-first-3d-assets-blender-mcp/` (narration, `ACTS.md`, `EVIDENCE-INDEX.md`). Next: I watch the master, someone runs the MCP route once so the "documented, not run" steps can become real, and only then does anything get posted. `BUILD-LOG.md` in the film folder lists the open items.

### 2026-10-06 — Say "3D model" or "AI model", never just "model"

- **Date and what I was working on:** 2026-10-06. Watching the first cut of the Assignment 3 film.
- **I tried / expected:** My feedback, in my words (dictation errors fixed): "The video in general looks great. But because you're talking about two models: when you talk about an AI model specifically, say AI model; when you talk about a 3D model specifically, say 3D model. In this particular video, when you refer to an AI model, have Liam say AI model, and when you're referring to a 3D model, have Liam say 3D model."
- **What happened:**
  - Claude Code went through every sentence of the narration. Every spoken "model" meant a 3D model, so each now says "three-D model" (the film's own spelling for Liam). Nothing in the film refers to an AI model except the protocol's name, "Model Context Protocol", which is a proper name and stays. The on-screen words match: "3D models" in the opening line, the key-terms card and the service labels.
  - Eight beats were re-voiced, and the pictures for those beats were retimed to the new audio, because the extra word shifts every cue after it.
- **What I did:** Gave the feedback above.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) edited the narration and re-voiced it; the act builders retimed their pictures.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** `narration.py` and `BUILD-LOG.md` in the film folder. Next: I watch the new master.

### 2026-10-06 — Publish the Assignment 3 film to both playlists

- **Date and what I was working on:** 2026-10-06. Publishing the Assignment 3 film.
- **I tried / expected:** My request, in my words (dictation errors fixed): "Looks great. Publish it to the @NikBearBrown YouTube channel, to both the Walker and the CSYE 7270 playlists. It should be in both. Make sure it's 4K."
- **What happened:**
  - Claude Code staged the 4K master in the upload folder, wrote the description by hand (chapters from measured times, the Your Turn prompt, a plain statement that the MCP route has not been run by the course), and uploaded it from there only. It is on Nik Bear Brown as **unlisted**: https://youtu.be/i-2NlEHaGjI. Making it public is a click in YouTube Studio, and I have not done it.
  - It is at the top of both "CSYE 7270 Virtual Environments and Real-Time 3D" and "Walker (Game AI)", checked by reading both playlists back from YouTube. English captions are attached. The file sent was 3840 by 2160; YouTube takes a few minutes to finish making the 4K version.
  - The publishing tool takes one playlist and refuses a video that is already uploaded, so the second playlist was added with a direct call to YouTube.
- **What I did:** Asked for it.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) staged, wrote the description, uploaded and checked.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** `youtube/PUBLISH-LOG.md` in the books folder. Next: flip it to public in Studio when I decide, and run the MCP route once.

### 2026-10-06 — Run the Blender MCP for real, build the Claude mascot, and film it

- **Date and what I was working on:** 2026-10-06. After the Assignment 3 film, building the Claude mascot in Blender with Claude Code and the MCP, and filming how.
- **I tried / expected:** My requests, in my words (dictation errors fixed): "Now let's see if we can use Blender and Claude and the MCP to create the Claude mascot, the one that we have at the end of all my videos ... build it with the next video being intended to then animate it. So build the Claude mascot as a 3D model in Blender, do a lot of pictures of it from different angles ... design it with the intent that it will be animated with the animations that you see there and possibly others." Then: "Make a film very similar to the one you just made on the assignment, walking through how to build the Claude mascot using Claude Code, the MCP and Blender." When Claude Code asked whether to run the MCP route for real (installing uv and the add-on, in a throwaway profile): "Yes, to all your questions. Try all those and just see what they do. This is an honesty report about what it can do and what it can't do. We're not trying to give a fake image of anything."
- **What happened:**
  - The MCP route was run for real for the first time. A headless Claude Code session built the mascot in Blender through the MCP: nine parts, nine calls, 104 seconds, and a separate script confirmed every size, place and colour matched the brief. It then rigged it (23 minutes) and exported a glb that Godot imports.
  - It also got things wrong, and the film says so: the first saved pictures were plain grey, it replaced a correct pixel reading with a wrong one, and its first rigging attempt moved every part 4 cm (it caught that itself).
  - Setup findings: the add-on's server starts by itself, with no password (a plain script ran code in Blender); disabling the add-on closes it.
  - **It found a bug in the assignment I wrote.** The `claude mcp add` command had `-e KEY=value` directly before the server name, which fails ("Invalid environment variable format: blender"). The assignment now puts the name first. The published Assignment 3 film still shows the old order in one beat; the chapter 3 text has the same command. Not yet corrected there.
  - The mascot film is built (8 min 56 s) and passes the machine checks. I have not watched it.
- **What I did:** Made the requests above and said yes to running everything for real.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) ran the install, the sessions and the checks, and wrote the film; Opus 5.5 sub-agents drew the pictures. The mascot itself was built by a second Claude model (claude-sonnet-4-6) through the MCP.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** `claude-mascot-3d/mcp-run/` and the film folder `claude-mascot-3d/youtube/claude-liam-lecture-claude-mascot-blender-mcp/` (books folder). Next: I watch the film; decide how to correct the Assignment 3 film's command; then the mascot gets its 18 animations.

### 2026-10-09 — Module one: why Godot, why Walker, conducting AI; three "Start Here" films

- **Date and what I was working on:** 2026-10-09. Deciding what the first module of the course must say, and asking for three films to open the course.
- **I tried / expected:** My requests, in my words (dictation errors fixed; some in substance, because they were relayed through a session summary): module one has to establish why Godot, why Walker, what Godot is, what Walker is, and that the course is done by conducting AI: Claude or Codex writes the code and the humans judge. "The first one is CSYE seven two seven zero. Conducting AI for games. The second is why Godot. The third is what is Walker and why. So we need those three films made. Using the lecture skill." I said Godot is probably the most natural fit for conducting AI now, that Unity and Unreal are building MCP connections that are still raw, and that they are catching up. Then: use the actual projects the students are going to build ("The Walker Jumpman has now become Claude Walker") as the real footage throughout the first three films. Earlier the same day I clarified that the folders in Walker are Godot's own MIT demo projects, including the rhythm game, which must be adapted into lessons for the Walker tutorial.
- **What happened:**
  - Before the films, real evidence was gathered on this Mac: a real run of Walker's publisher, the real conducting records of the Jumpman and Clawd projects, a real "no bridge" Godot demo (an agent adding a Label to Walker Pong by editing its text file), and real Godot captures of the projects.
  - **My premise was only partly supported.** Godot has no official MCP server. Unity (open beta since 2026) and Unreal 5.8 (Experimental) both have official ones. Unity scenes are text too. Godot's real advantages are its text scenes, complete command line, MIT licence and no account. The "Why Godot" film says this.
  - Walker turned out to be written rules and a habit, not software that enforces them. The installed Godot guide assumes C# while the example games use GDScript. The committed public version installs 11 files; the larger 54-file kit is only in the working tree. The "What is Walker" film says this.
  - The records of the Clawd project contain no human finding: the play-test is still pending, the design gates are unsigned.
  - `claude -p` could not log in on this Mac (OAuth expired), so the Godot demo ran as a fresh Claude Code subagent with its limits stated in the prompt, not enforced. I need to run `/login` in a terminal for any further headless runs.
  - The three films were built to a 4K master. Nothing is published.
- **What I did:** Made the requests above.
- **What Claude or another person contributed:** Claude Code wrote the narration, ran the evidence, and built the films with Opus 5.5 sub-agents.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** `youtube/_conducting-series-evidence/` and the three film folders `youtube/claude-liam-lecture-csye-7270-*` (books folder). Next: I watch the films; decide on publishing; adapt the Godot demo projects into Walker lessons (Pong first).

### 2026-10-28 — A jobs guide for CSYE 7270, from a pasted list of engine jobs

- **Date and what I was working on:** 2026-10-28. Turning a list of jobs that deep Unity, Unreal and Godot skill can lead to into a guide for this course.
- **I tried / expected:** I pasted a list compiled by an AI assistant (jobs for deep Unity, Unreal and Godot skill plus agentic workflows). My words, dictation errors fixed (CSYE 7270 for "CSYE720"): "Rewrite this for the CSYE 7270 Virtual Environments class. Under a folder called jobs, rewrite it for the kinds of jobs and the kinds of skills. That one's needed. So put a document under a folder called jobs in CSYE 7270 for jobs people might look at, and then we need to add these. To Lectern." In substance, relayed through a session summary and not in my exact words: the same message asked for these titles to be added to Lectern and for early-career game jobs to be posted to a Discord channel. Those went to a separate session and are not part of this entry.
- **What happened:**
  - The list was treated as an unchecked draft. Its title lists are the assistant's synthesis, not a survey of postings.
  - The headline numbers held when checked against their sources: the GDC 2026 survey (28% laid off in two years, 33% in the US, 74% of students worried, Unreal 42% and Unity 30% as primary engine, 52% saying generative AI hurts the industry), the Unity AI open beta with an official MCP server, and Unreal Engine 5.8's experimental MCP plugin.
  - Four details were wrong or overstated: Godot's 11% is a share of newer indie developers, not of all developers; the "6–8+ years" posting asked for 8+; the Rovio posting lists Unity as a nice-to-have, not a requirement; the "Simulation Environments Engineer" link is a differently titled OpenAI posting.
  - None of the eight example links could be confirmed as an open job today: three show removal dates (one from November 2025), two return "gone" or "not found", three could not be fetched.
  - Several lines in the list are the assistant's opinion with no source (sectors outside games being steadier, pay tracking ML, AEC being less hostile to generative AI). They are marked as opinion or not verified in the guide.
  - The course's own listing sample (781 game listings read on 2026-10-20, local) was recounted: Unreal in 204, Unity in 120, Godot in 3.
  - Some sources refused automated requests (HTTP 403). Those pages were not fetched; the claims that rest on them are marked "search only" in the fact check.
  - The `jobs/` folder is new and not in the repo's `.gitignore`, so it was added to the repo's local exclude file (`.git/info/exclude`, not a tracked file) to keep it from being committed by accident.
- **What I did:** Made the request above.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) read the list and the course, checked the claims, and wrote `jobs/README.md`, `jobs/guide.md`, `jobs/fact-check.md` and `jobs/role-titles.json`. Its judgment calls, for me to check: grouping the fifteen source groups into eleven families; splitting a source row into separate titles only where each side is a complete title (202 titles from 158 rows); marking `names_ai` from the title text alone; saying that the course teaches no Unity or Unreal project, no C++ or C#, and no team work, based on a search of the chapters and assignments rather than a full read; and the verdicts on the five search strings, which were run through a general web search, not a job board.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** `jobs/` at the root of the course folder (new; not committed, not pushed). Next: I read the guide; decide whether to push it and whether to un-ignore the folder; the Lectern and Discord requests go through the other session.

### 2026-10-28 — Game jobs for the whole class, a separate job search for one person, and the ai-jobs question

- **Date and what I was working on:** 2026-10-28, later the same day. Finding real game jobs for everyone in the class, a narrower search for one person starting a career, and making sure the ai-jobs box learns about new job categories.
- **I tried / expected:** My words, dictation errors fixed, and the person's name withheld because this repo is public.
  - About the ai-jobs repo: "So anytime we add new job categories, the AI jobs running on the Hetzner box should be updated. I don't think it is. So anytime that a new job listing like game jobs or designer, engineer jobs or whatever jobs gets added, the Hetzner box needs to know in order to update the AI jobs repo."
  - With a pasted resume of a student starting a career in games programming: "You should be looking for game jobs for everyone in jobs, etc., for everyone in the class. Also create a specific job search for [the person], which will be posted to [their] Discord channel. So all of the game jobs should also be filtered for [them], who is just beginning [their] career as a game programmer. ... [They] should also get entry-level remote anything that fits. [They are] willing to take any kind of remote entry-level type work. If it's local, in Utah, [they] can take something there. Otherwise, it would be contracted remote work open to game testing, game development, development. [They know] Unreal, Unity, and" (the message ended there; I did not guess the rest).
  - Then: "I think I pasted the hook in for [the] channel. If not, I just copied it. And it's in the ... copy space of a copied thing right now." ("hook" is a webhook; "copy space" is the clipboard.)
  - Then, with a screenshot of the channel: "just a message to the [person's] channel so I know that you can. Again, [their] jobs will be posted to [their] channel. This is a subset of all game jobs for entry-level remote and near [them]. And contract."
  - Then, clicking the "Copied" button after being asked to copy the webhook: "Copied" (the clipboard was empty when checked).
  - Then: "For [the person], you can add game tester roles as well. That wouldn't be appropriate for the master students, but for" (the message ended there; I did not guess the rest).
  - Then: "I just copied the web hook URL."
  - Then he pasted how the channel showed the test message, timestamped 7:00 PM: "Professor Bear APP: Update: Test post. This is a test line so Professor Bear can see posting works. Early-career, remote, Utah and contract game jobs will be posted in this channel."
- **What happened:**
  - ai-jobs: a separate session looked at it. Its report, which I have not re-checked: the Hetzner box is healthy and pulls `main` every day, and the break is upstream. Nothing rebuilds the category lists from their sources, new companies wait for the weekly probe, an empty category is not shown, and nothing links Lectern's lists or the new `jobs/role-titles.json` to ai-jobs. It built a fix on a local branch (27 tests pass); it was not pushed and not tested on the box.
  - Class-wide list: the 35 `game-jobs` boards were read again into a scratch folder (2,419 postings, 35 of 35 boards answered). 92 intern, entry and junior roles at 17 studios were found, 61 of them in the United States or Canada, 37 programming-type, 5 QA or test. Remote is rare: 3 flagged remote in the United States, 2 more in other countries. 82 of the 781 listings from 2026-10-20 had already left their boards, including 10 of the 83 early-career ones.
  - Two postings were read in full and both have graduation-year rules (Insomniac: expected graduation by December 2029; Riot: graduating in 2028; Riot's applications close 2026-11-06).
  - The narrower search, kept in the private notes folder and not in this repo: nothing verified open is both remote or Utah, entry-level, and eligible. Avalanche in Salt Lake City lists four openings, none entry-level. Most web leads for remote game testing and contract Unity, Godot and Roblox work were closed, removed, limited to other countries, or aggregator pages with no studio behind them. Four leads with catches are written up there.
  - Game testers, added at his word: the 47 QA-worded game postings on the 35 boards were sorted. None at intern or entry level is remote or in Utah. The entry-level ones in North America are three Epic Games test-automation (SDET) roles on-site in North Carolina and Washington, which are programming jobs, not manual testing; the others are outside the United States. A web search turned up a Roblox DevForum post paying Robux per bug report, an 8-month remote contract limited to people eligible to work in Canada, a Vancouver on-site contract, and a few roles that ask for years of experience. Nothing verified open that is remote in the United States or in Utah. Written up in the private notes file; the class-wide list was not changed.
  - The Discord webhook: three early clipboard checks held no webhook (something else, a channel link, then 1,652 characters of other text), and two more after the "Copied" button found it empty. After "I just copied the web hook URL" the clipboard held a webhook. One read-only request to Discord showed it belongs to the named channel in the SEIS AI Lab server (both ids matched), so it was saved in the folder of saved webhooks (owner-only), and the approved test line was sent: Discord answered HTTP 204. His paste above shows it arrived. The webhook text was never printed or written anywhere else.
- **What I did:** Made the requests above, copied the webhook (it took three tries to get it onto the clipboard), approved a test post, and pasted back how the channel showed it.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) re-read the boards, wrote `jobs/openings-2026-10-28.md` (a script wrote every table row), searched the web and the public job APIs for the narrower list, and wrote the private notes file. Judgment calls for me to check: "entry-level" means the collector's intern, entry or junior level or "intern" in the title; companies outside games (simulation, autonomy, AI) were left out; "remote" means the location text or an Ashby remote flag, which does not say remote from where. A second session did the ai-jobs diagnosis.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** `jobs/openings-2026-10-28.md` (new; not committed, not pushed). The narrower search (now with game tester roles) and the first-list draft post are in the private notes folder; the test line was sent to the channel (HTTP 204) and the first list is unsent. Next: I read the narrower search and say whether to post the first list; I also say whether the five QA and test rows should come out of the class-wide list, since he said testers would not suit the master's students (the sentence was cut off). For ai-jobs, I decide whether to push its branch for a test on the box.

### 2026-10-29 — The first job list posted to one student's channel

- **Date and what I was working on:** 2026-10-29. Posting the first list from the narrower job search (the 2026-10-28 entry above) to that student's Discord channel.
- **I tried / expected:** After being asked whether to post it, I clicked "Post it" and said: "Post it."
- **What happened:** The list was posted to the channel and Discord answered HTTP 204. A dry run first showed the exact message. It says: 35 studio boards were checked on 2026-10-28; nothing remote and entry-level fits as written (one studio's remote gameplay-programming intern wants a graduation date by December 2029, another's remote software intern closes November 6 and wants 2028 graduates); the Salt Lake City studio lists four openings, none entry-level; one remote Roblox QA studio is worth asking; Epic's test-automation intern is the closest tester fit with eligibility not yet read; all unreviewed. It holds no paths, contact details, other people's names or webhook.
- **What I did:** Approved the post.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) ran the dry run and the post. The text is the draft from the private notes file plus one sentence on tester roles.
- **What I understand now / still do not understand:** Not yet recorded.
- **Evidence and next step:** Discord's HTTP 204 answer. Nothing else was posted. Next: I read the narrower search; I say whether the five QA and test rows come out of the class-wide list; I say whether `jobs/` and these log edits are pushed.

### 2026-11-06 — Run the game-jobs collector by hand, then fix its repost bug

- **Date and what I was working on:** 2026-11-06. The game-jobs collection in `game-jobs/` (read-only fetches of 35 public job boards; the same weekly refresh also covers a wider design-engineering collection kept for another course).
- **I tried / expected:** The weekly scheduled runs of 10-26 and 11-02 had written nothing, so I was asked whether to run the collectors by hand. I said: "Run them." Later, asked whether to apply a repost fix to both collectors, I said: "Fix both." What I expected is not stated.
- **What happened:**
  - **The run.** All 35 boards answered. 2,378 postings were read; 179 new, 27 updated, 168 expired; 792 active from 27 companies. The report is `game-jobs/reports/summary-2026-11-06.md`.
  - **The scheduled runs.** They still have no explanation: the scripts work by hand, and the 10-26 and 11-02 sessions ended after a few seconds with no summary.
  - **Duplicate lines.** A second session ran the same collector at the same moment, so every line appended that day is in `listings.jsonl` twice (374 extra lines). The reports take the last line per URL, so their counts are right. The file is append-only, so the copies were left until I was asked. I said: "Remove them." Claude Code then copied the file to `game-jobs/listings.jsonl.bak-2026-11-06-before-dedupe` and removed only the second copy of that day's block (374 lines, one contiguous run that was an exact copy of the 374 lines before it). The file went from 1,542 to 1,168 lines; the 973 URLs, their last lines and the 805 active are unchanged, and no exact duplicate line is left.
  - **A bug.** When an employer reposted a role under a new id, the collector dropped the new posting as a company+title+location duplicate, then marked the old one expired, so an open role vanished from the active set. Of the 168 expirations, 11 were confirmed reposts; 19 postings had been dropped as same-key duplicates.
  - **The fix.** A same-key posting is now a duplicate only while the older URL is still on its board; if the older URL is gone it is added as a new line with `reposted_from` set to the old URL. It was tested first on a scratch copy; the saved board data of that day was re-run with no network. 13 lines were added (11 reposts, plus 2 postings that the earlier runs had not recorded), the old lines are byte-identical, and the active count is now 805. 6 true duplicates are still dropped.
  - **Two small changes with it.** A second run on the same day writes its log as `run-<date>-2.json` instead of overwriting the first, and `report` takes `--suffix` and refuses to overwrite an existing report. The corrected report is `game-jobs/reports/summary-2026-11-06-b.md`; the first report was left as it was.
- **What I did:** Said "Run them," "Fix both," and "Remove them." I have not read the code change.
- **What Claude or another person contributed:** Claude Code (Sonnet 5.5) ran the collector, found the bug and sized it, wrote and tested the fix, re-added the reposted roles, and wrote the corrected report. The same fix was made to the wider design-engineering collector, where 46 roles were re-added; its details are in that course's folder, not here.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `game-jobs/listings.jsonl` (append-only; last line per URL), `game-jobs/logs/run-2026-11-06.json` and `run-2026-11-06-2.json`, `game-jobs/reports/summary-2026-11-06.md` and `summary-2026-11-06-b.md`, `game-jobs/game_jobs.py`, and the backup `game-jobs/listings.jsonl.bak-2026-11-06-before-dedupe` (the file as it was before the copies were removed; delete it only when I say so). `game-jobs/` is not tracked in this repository, and nothing here is committed or pushed. Next: why the scheduled runs wrote nothing is still open.

---

### 2026-11-16 — Normals on the exam: the definition only; short commands for the practice coach

- **Date and what I was working on:** 2026-11-16. Settling the open readings in the exam cheat sheet, and the practice coach.
- **I tried / expected:** Going through the cheat sheet's "For Bear" readings, I said: "So what a normal is." I also asked for one-word short commands in all three courses' practice-exam prompts: "All three classes need shortcut commands. Add this to the end of the shortcuts to the end of all three exams and push again."
- **What happened:**
  - Topic 6 (Normals) in `glossary/EXAM-CHEAT-SHEET-FULL.md` now asks only what a normal is: the direction a surface faces. Flipped normals and normal maps are no longer listed. The coach's knowledge file was rebuilt from the sheet.
  - This exam has no case questions, so the coach's commands are question, exam, drill, topics, cheatsheet, hint, another and key; "case" says so and gives a multiple-answer question instead.
  - The other "For Bear" readings in the cheat sheet are still open (PBR was settled on 2026-11-15).
- **What I did:** Gave the normals call and asked for the commands and the push. I have not read the changed files.
- **What Claude or another person contributed:** Claude Code edited the cheat sheet, rebuilt the coach's knowledge file, wrote the commands into `glossary/exam-coach/CLAUDE-PROJECT-INSTRUCTIONS.md` and `GPT-INSTRUCTIONS.md`, pushed, and wrote this entry.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `glossary/EXAM-CHEAT-SHEET-FULL.md` topic 6, `glossary/exam-coach/`. Next: the remaining "For Bear" readings, then the picture questions for the exam forms.

---

### 2026-11-17 — Midterm coach v2.1: works without guessing when the sheet is missing, and the command clashes fixed

- **Date and what I was working on:** 2026-11-17. The CSYE 7270 midterm coach (a claude.ai Project).
- **I tried / expected:** I tried the coach and it answered that the exam sheet wasn't attached, so it couldn't list topics. I said *"apparently the midterm prep prompt that you gave me does not have topics on it. Obviously, it needs topics."* Then I pasted a full spec for v2.1: find or build EXAM-CHEAT-SHEET.md and check every slide citation; add a missing-sheet rule; fix the clashes between "quiz", "help", "topics", "hint", "drill", "another" and "key"; one way to draw pictures that prints; check every input. Then: *"Yes, push."*
- **What happened:**
  - The sheet existed but had never been uploaded to the Project. All 62 slide citations match the decks; none needed correcting.
  - The "Not on this exam" list now names Unity and Unreal, node class names and built-in names explicitly.
  - v2.0 called shaders a critical topic; the sheet marks only topic 17 and camera pan, tilt and roll as critical, so the instructions now match the sheet.
  - Beyond the spec, five more clashes were fixed, including one-word answers like "B" being read as unknown commands, and no path for grading a full practice exam.
- **What I did:** Found the failure, wrote the spec, said push. I have not tried v2.1 in a Project yet.
- **What Claude or another person contributed:** Claude Code checked the citations and the sheet, wrote v2.1, the change log and the README update, walked every command through v2.1, pushed, and wrote this entry.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `glossary/exam-coach/CLAUDE-PROJECT-INSTRUCTIONS.md` and `glossary/exam-coach/knowledge/EXAM-CHEAT-SHEET.md` (both corrected in place, at the paths in my announcement), `glossary/exam-coach/CHANGELOG.md`. I said: *"We want things in the old path. We want to update that file. We don't want to create another file, version 2.1, version 2.2, version 2.3, etc. The reason why we're changing it is the file has some errors in it. We do not want files with errors on the GitHub."* So the separate v2.1 files were removed, and the GPT instructions were corrected the same way. Next: paste the instructions into the Project, upload the sheet, and try it.

---

### 2026-11-17 — Midterm coach: the exam topics are now inside the instructions

- **Date and what I was working on:** 2026-11-17. The CSYE 7270 midterm coach, a Claude Project.
- **I tried / expected:** I tried the corrected coach and it still refused: the sheet wasn't loaded. I said: *"If you're creating something for a Claude project, you have to give it the information where to find that stuff. That means if the Claude project has to go to a public repo and download it, fine. But it makes more sense just to list the effing topics in the project. Why is this so difficult?"* I expected the coach to work from the instructions alone.
- **What happened:** The whole exam sheet (24 topics, what to know, slides, and the "Not on this exam" list) is now the last section of `glossary/exam-coach/CLAUDE-PROJECT-INSTRUCTIONS.md`, at the same path as the announcement's link. The rule that refused without an uploaded file is gone. `knowledge/EXAM-CHEAT-SHEET.md` stays for reading and for the GPT version; uploading it is now optional.
- **What I did:** Tried the coach, found it still refused, said list the topics in the project.
- **What Claude or another person contributed:** Claude Code had started building the sheet into the instructions the first time, then followed my later spec for a separate upload instead. It built the sheet in, removed the upload rule, updated the README and the change log, pushed, and wrote this entry.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `glossary/exam-coach/CLAUDE-PROJECT-INSTRUCTIONS.md` (section "THE EXAM CHEAT SHEET"), `glossary/exam-coach/CHANGELOG.md`. Next: paste the instructions into the Project again and try "topics".

---

### 2026-11-20 — What goes in next Tuesday's pitch video: the game in brief, every GDD section, and an appendix on what is real

- **Date and what I was working on:** 2026-11-20. The pitch video for the game class next Tuesday, read as November 24.
- **I tried / expected:** My words. The message opened "Tune in for next Tuesday's video", read here as "For next Tuesday's video"; "criterion" in the fifth sentence may be a dictation error for "version", and is left as said.
  > "For next Tuesday's video for the game class. Clearly, what is the game? Sort of what is the idea of the game? Should be there. So the first is, what is the game? So an executive summary on the game. The second thing is, look in the game design document. In fact, you can create a game design document and use this as the basis of a video. What is the artwork? What is the mechanic? What is all that? So look in the current criterion of the game design document, what it does. So everything in the game design document should be there. So what is your mechanic? What is your art? Whatever. And then sort of, is this realistic? Have you started any of this stuff? Do you have any things built? Can you build the art? Where are you getting the art? Where are you getting the animation? That all goes in the appendix. So basically, clear executive summary. What is the game? What is the goal of the game? Then look in the current game design document tool and see what are the components of it. Each one of those should be there. So list them now. And then just a final appendix of, oh, I'm going to use Mixamo for my models. I'm going to use, you know, Midjourney for art. Wherever people, I'm going to use the Unreal store. I'm going to use the Unity store, where I'm getting the stuff."
- **What happened:**
  - The current GDD tool is Zelda: Walker's `/gdd` skill, and the public prompt `prompts/zelda-gdd.md` in Walker. Its full GDD has sixteen sections: metadata; vision; pillars; core loop; player-experience goals; mechanics; systems; progression; world; narrative; characters; features; out of scope; technical; risks; open questions.
  - The tool has no section for art and none for sound or music. Because I asked "What is the artwork?", the outline adds both, taken from Assignment 4's list ("Graphics and Styling", "Music and Sound Effects").
  - The outline is `assignments/pitch-video-gdd-outline.md`. Part 1 is the game in brief: what it is, the goal, one picture. Part 2 is sixteen beats: the fourteen GDD sections left after metadata (the title card) and vision (Part 1), plus art and sound. The appendix asks what exists, what is started, whether one person can build it by December 20, and where each asset comes from (Mixamo, Midjourney, the Unity Asset Store, the Unreal store, which is now called Fab, and others), with a licence check for each.
  - Assignment 8 (the pitch film, due 2026-11-22 on Canvas, 2–4 minutes, seven questions) was not changed. The outline overlaps it but is not the same, and sixteen GDD beats will be hard to fit in 2–4 minutes.
- **What I did:** Gave the instructions above.
- **What Claude or another person contributed:** Claude Code (Opus 5.5) found the GDD tool's section list, noticed that art and sound are missing from it, wrote the outline, and wrote this entry. Not yet checked by me.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `assignments/pitch-video-gdd-outline.md` (new; not committed, not pushed). Next: I read it and decide whether it replaces Assignment 8's seven questions or sits beside them, and whether it goes to Canvas and GitHub.

---

### 2026-11-20 — Assignment 8 rebuilt around the GDD, with the seven questions kept

- **Date and what I was working on:** 2026-11-20, later the same day. Assignment 8, the pitch film, after reading the outline in the entry above.
- **I tried / expected:** Asked whether the outline should replace Assignment 8's seven questions, I clicked "Replace the seven". Then I pasted Assignment 8's seven questions (all seven, word for word) and said: "also add this".
- **What happened:**
  - Read together: the outline goes into Assignment 8, and the seven questions stay. The film's order is now: Part 1, the game in brief (what it is, the goal, one picture); Part 2, the GDD (sixteen beats: Zelda's fourteen sections after metadata and vision, plus art direction and sound and music); Part 3, the seven questions, unchanged; Appendix, is this realistic (what exists, what is started, can one person finish by the final, where each asset comes from, with a licence check).
  - Part 3 opens with one line saying where the questions overlap earlier parts (1 with the game in brief, 5 with the feature list and out of scope, 6 with risks): answer each once.
  - The 2–4 minute length was removed ("no fixed length; one picture and a sentence or two per beat"), because about twenty-five beats do not fit in four minutes. My call to confirm.
  - The pitch's 30 points were re-split by Claude to cover the new parts: game in brief 3, GDD 7, what and who 4, unique value 3, what it proves 3, why this project 2, scope and risk 2, appendix 4, shown not asserted 2. My call to confirm. The 50-point total and the other components are unchanged.
  - Days 1–2 of the five-day shape now start from the GDD. The `pitch/` folder adds `GDD.md` (or a link to the GDD at the tagged commit), and `PROJECT-BRIEF.md` now holds the game in brief, the seven answers and the appendix, still ending with the exists today / will exist lists that Assignment 10 uses.
  - A stray "bash" line above the Brutalist clone command was removed.
  - The separate outline file, `assignments/pitch-video-gdd-outline.md`, was an uncommitted draft; its text is now in Assignment 8 and the file was removed.
  - The due date was not changed: the file says "five days from release; Canvas shows the date", and Canvas and the schedule still say 2026-11-22. I had said "next Tuesday".
- **What I did:** Chose "Replace the seven", then pasted the seven questions and said "also add this".
- **What Claude or another person contributed:** Claude Code (Opus 5.5) rewrote Assignment 8, re-split the rubric, removed the draft, and wrote this entry. Not yet checked by me.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `assignments/08-final-project-pitch-film.md` (changed locally; not committed, not pushed, not on Canvas). Next: I read it; confirm the length and the point split; say whether the due date moves to Tuesday; then push it and update Canvas.

---

### 2026-11-20 — Push the new Assignment 8

- **Date and what I was working on:** 2026-11-20, later the same day. The rebuilt Assignment 8 (the entry above).
- **I tried / expected:** Asked whether to push the new Assignment 8 to GitHub, I said: "Push it."
- **What happened:** `assignments/08-final-project-pitch-film.md` was pushed in the same commit as this entry, exactly as described above: the game in brief, the sixteen GDD beats, the seven questions, the appendix, no fixed length, and the re-split pitch points. It is not on Canvas yet, and the due date was not changed (the file says Canvas shows the date; Canvas says 2026-11-22).
- **What I did:** Said "Push it."
- **What Claude or another person contributed:** Claude Code (Opus 5.5) checked that the GitHub copy had not changed since, pushed, and wrote this entry.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `assignments/08-final-project-pitch-film.md` on GitHub. Next: update the Canvas page; say whether the due date moves to Tuesday; when the GDD tool's art and sound sections are published, fix Assignment 8's line that says the tool has none.

### 2026-12-10 — Claude Desktop on the Northeastern account, no API key

- **Date and what I was working on:** 2026-12-10. Setup instructions for all three of my classes.
- **I tried / expected:** I said *"For all classes, create a document on, you don't really need the Claude API, how somebody can download Claude Desktop, just like we are doing right now. Point Claude Desktop and give them access to their data, and have the language models run locally through the Northeastern Claude account rather than having to use an API key. So make a README on instructions, post it to all 3 classes, and show me the README."*
- **What happened:** A new page, `prerequisites/claude-desktop/README.md`, is in this repository and in the INFO 7375 Prompt Engineering and INFO 7375 Computational Skepticism repositories. It covers the first Northeastern sign-in, requesting a Premium seat, installing the app, giving Claude one course folder in the Code tab, Chat for students without Premium, and sending prompts from scripts with `claude -p` instead of an API key. Two findings shaped it. Northeastern's portal lists Claude Code only under Claude Premium, a seat granted by request, so the page tells students to request one. And the language model does not run on the student's computer: the app, the files and the commands do, and the model answers from Anthropic's servers through Northeastern's plan. The page says so plainly.
- **What I did:** Asked for it.
- **What Claude or another person contributed:** Claude Code (Opus 5.5) read Northeastern's Claude portal and Anthropic's documentation on 2026-12-10, wrote the page, and ran its two `claude -p` examples, which worked with no API key set. It pushed the page. This repository has no prerequisites index, so nothing in it links to the page yet; the Canvas page needs the link. I have not read it.
- **What I understand now / still do not understand:** Not yet stated by me. Open: whether every student should request a Premium seat.
- **Evidence and next step:** `prerequisites/claude-desktop/README.md`. Next: read it; post the link on Canvas.

### 2026-12-10 — No API key in student work, and Claude needs an internet connection

- **Date and what I was working on:** 2026-12-10. The Claude Desktop setup page (the entry above).
- **I tried / expected:** I said *"Yeah, so they should not include any API key because, again, you should not be putting API keys on the GitHub. And the entire point is that they don't need an API key. Yes, the model does not run on their laptop. So they need an internet connection. If you think the obvious, that they need an internet connection, is added, add that. Yes, they need an internet connection to run. The entire point is they do not need an API key to run, nor do I need an API key to validate because I'll run it locally as well."*
- **What happened:** The Claude Desktop page now says, in its summary and in Step 6, that no API key goes in code, a repository or GitHub, and that work is checked by running it locally on the instructor's computer, signed in to Claude, so code that needs a key will not run there. It also says Claude needs an internet connection and does not work offline: a "What you need" list and a troubleshooting row. The same change is in the other two course repositories.
- **What I did:** Made the calls.
- **What Claude or another person contributed:** Claude Code (Opus 5.5) made the changes and wrote this entry.
- **What I understand now / still do not understand:** Not yet stated by me.
- **Evidence and next step:** `prerequisites/claude-desktop/README.md`. Next: read it.

---

## GitHub pushes

| Date | Commit note |
|---|---|
| 2026-09-25 | Add fall-2026 roster and nik-bear-brown example folder |
| 2026-09-25 | Move Assignment 2 notes into assignment-2/ with its own log |
| 2026-09-25 | Add assignment-2 folders for everyone; rename mine to match |
| 2026-09-25 | Record everything I said today; rule: all my words go in the log |
| 2026-09-25 | Log my request to post Assignment 2 to Canvas |
| 2026-09-25 | Log my request for the on-model/off-model riff film |
| 2026-09-25 | Log my request for the riff film's YouTube text |
| 2026-09-27 | Log my request to adapt the course chapters to Godot |
| 2026-10-06 | Log my request to rebuild the course modules into a full Godot, Walker and Claude Code course |
| 2026-10-06 | Log my request to push the course repo to GitHub |
| 2026-10-06 | Log my request for a very basic Blender assignment as Assignment 3 |
| 2026-10-06 | Log my request for a film of Assignment 3 |
| 2026-10-06 | Update the Assignment 3 film entry: master built, nothing published |
| 2026-10-06 | Log my feedback: say "3D model" or "AI model", never just "model" |
| 2026-10-06 | Log my request to publish the Assignment 3 film to both playlists |
| 2026-10-06 | Log the real MCP run, the Claude mascot and its film |
| 2026-10-09 | Log my request for the three Start Here films and what they found |
| 2026-11-16 | Exam practice prompt: add one-word short commands (help, question, exam, drill, topics, hint, another) |
| 2026-11-16 | docs(exam): normals asked as the definition only; log the 2026-11-16 calls |
| 2026-11-17 | docs(exam): midterm coach v2.1, the final exam sheet and the change log; README points at v2.1 |
| 2026-11-17 | fix(exam): midterm coach corrected in place at the announced paths; no separate version files; GPT instructions and the full sheet corrected to match |
| 2026-11-17 | fix(exam): the midterm coach carries the exam sheet inside its instructions; no upload needed |
| 2026-11-20 | Log my request for the pitch video outline: the game in brief, every GDD section, an appendix |
| 2026-11-20 | Log Assignment 8 rebuilt around the GDD, with the seven questions kept |
| 2026-11-20 | Assignment 8: build the pitch film from the GDD, keep the seven questions, add the appendix |
| 2026-12-10 | docs(prerequisites): Claude Desktop with the Northeastern account, no API key needed |
| 2026-12-10 | docs(prerequisites): Claude needs an internet connection; no API key in code, repositories or GitHub |
