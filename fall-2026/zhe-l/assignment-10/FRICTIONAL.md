# FRICTIONAL — Final Project: From Brief to Export (Assignment 10)

My Assignment 9 log is in `../assignment-9/FRICTIONAL.md`.

## Entries

### 2026-12-20 — Reading the assignment, settling the resource loop, writing CHANGE-BRIEF, first upload

- **Date and what I was working on:** 2026-12-20. Reading the Assignment 10 brief, working out what is still missing before submission, then deciding what this assignment builds and writing CHANGE-BRIEF (which has to be committed before the first prompt that asks an agent to write code).
- **I tried / expected:**
  - I expected to start straight on saving. Claude listed the gaps: the Assignment 9 drone still lives only in its test map, not in a real game scene; there is no save, start menu, export preset, GDD.md, audit, HANDOFF or PERFORMANCE, and no films.
  - I asked why the drone has to be in the real game. Claude quoted the assignment: this time the Assignment 9 technique has to work in real play, plus an audit of our own.
  - I decided to save the tablet's files first, and then proposed a resource loop: the base is the subway map; you deploy through a tunnel mouth to a second subway map with materials and the drone; you unlock the door of the other tunnel with Locke to extract back to the base; the backpack and boxes are saved; and B builds computer desks and boxes from materials such as iron sheet.
- **What happened:**
  - Claude first listed all four tunnel mouths at both ends of the map, but we only use the half with the columns, where there are only two usable arches (`SouthLeft` and `SouthRight`, side by side at the track end). I asked it to take screenshots so I could check we meant the same thing.
  - Decided: the raid map is entered at `SouthRight` and left through `SouthLeft`; the base always spawns the player at `SouthRight` and deploys from `SouthLeft`; walking into `SouthLeft` shows the same kind of interaction prompt as today, "F: Deploy", and F opens a map-selection screen (not on the tablet); the raid map is the Assignment 9 `drone_test_layout.tscn` as it is; building has no workbench for now.
  - Bullets do no damage this time, because I have not designed the medical system at all, so there is no death. The film's "failure and recovery" will be a Locke unlock that fails and is done again.
  - Saving: the red-pen layer goes into the JSON as Base64 (so "write a temp file, then rename" works); the tablet's files, the backpack, the boxes and the furniture each get their own file; saves happen only on leaving the base, on extracting back to it, every 10 minutes in the base and when the window is closed in the base, never inside the raid map; problems are shown on the game screen.
  - The audit checks whether the drone can still see the player while the lock panel is open. Export comes last; the templates are installed now.
  - The Assignment 8 pitch list: the faction testimony and the task are postponed, because there is no story yet and the player has no weapons or similar systems, so the resource loop comes first to prove the core gameplay; walking with the tablet raised is only partly there, with no walk animation yet. I asked why the tablet sounds I made in Assignment 2 were not in the game: they were only ever in `design/`, never converted to OGG or wired in. The walk animation and the tablet sounds are scheduled after the loop, before the films.
- **What I did:** Made every decision above, and confirmed each open point in the brief through multiple-choice questions.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) read the assignment, my GDD, my item spreadsheet and my design notes, checked the code, the save folder on this machine and the export templates, took the screenshots of the arches, drafted the brief's structure and the save rules (read order, error table, tests, predictions), wrote my decisions into the brief and my design notes, and translated the brief into English. Listing all four tunnel mouths was its mistake; I pointed it out.
- **What I understand now / still do not understand:**
- **Evidence and next step:** `walker-survival-shooting/CHANGE-BRIEF.md` (this upload). Next: run the existing tests once to record the baseline, then move the backpack and box data into the backend.

---

## GitHub pushes

| Date | Commit note |
|---|---|
| 2026-12-20 | First A10 upload: CHANGE-BRIEF (before the first prompt that asks an AI to write code) and this FRICTIONAL. |
