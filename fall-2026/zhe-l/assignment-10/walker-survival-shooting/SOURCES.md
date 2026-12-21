# Sources

## Starting point
- Started from: an empty Godot 4 project, created by me in Godot 4.7.2-stable (Windows).
- Assignment 5 starts from my Assignment 3 project (tag `a3`) plus the character body/brain and tablet logic written after it (first Assignment 5 upload).
- Assignment 7 starts from my current working project after Assignment 6 (adds the tablet OS with its desktop, windows, taskbar and This PC app, and the new tablet model PROP-TABLET-03), with every script's comments translated into English. Two exceptions: `godot/shaders/pad_base_light.gdshader` keeps my own Chinese comments (hand-written shader; no agent edits it), and the Chinese column of the two translation tables is left out of this copy (so `project.godot` lists only the English translations, and the This PC demo scene preloads only the English table).
- Assignment 9 continues the Assignment 7 version of this file and adds the rows and sections recorded since: the tablet UI icons and font, the enemy concepts, the patrol drone model, the drone's ? / ! icons and the drone's gunshot, plus the main-character rows (model export and two-handed tablet animations) and the later status of rows that were still open in Assignment 7.
- Assignment 10 continues the Assignment 9 version of this file and adds the rows and sections recorded since: the test door and keypad lock models and their animations, the patrol drone idle animation, the backpack and Locke app icons, the main character's start-screen, walk and run animations (and the later re-exports of the model), the parts crate placeholder, the Delta X visual study, the game OGG copies of the three Assignment 2 tablet sounds, the Godot export templates, and the labor separation and supervisory capacities for Assignment 10.

## Generative models
| Model | Developer | Version | Where it ran | License / terms | Used for |
|---|---|---|---|---|---|
| ChatGPT image generation | OpenAI | The exact image model version is not shown in the ChatGPT interface | ChatGPT, on a Plus plan provided through my student membership (I paid nothing) | OpenAI Terms of Use | Character reference drafts, the accepted turnaround, the extra character views (2026-10-09), the tablet reference images (2026-10-08), and the pixel-art taskbar avatar (AVATAR-SPRITE-02, 2026-11-22, through the image tool in Codex) |
| ChenkinNoob-XL | ChenkinNoob / ChenkinLab (fine-tune of NoobAI-XL, which builds on Illustrious-XL and SDXL) | V0.5 (`ChenkinNoob-XL-V0.5.safetensors`) | Locally, in ComfyUI on my own computer | fair-ai-public-license-1.0-sd with added terms, including a ban on commercial use. Fine for coursework; it would matter if the game were ever sold | Early character drafts (all rejected) |
| Claude Code | Anthropic | Claude Opus 5.5 (`claude-opus-5-5`) | Claude Code desktop app; writes Blender Python through the Blender MCP and Godot scene files directly | Anthropic terms | Builds 3D assets in code from basic shapes: the chair, the tablet, the two weapon crates, the two computer desks, and the subway base greybox (the professor confirmed these count as generated assets). For Assignment 7 it also keys animation in Blender on the commissioned main-character rig, renders frames from it (AVATAR-SPRITE-01), and edits sprite pixels (AVATAR-SPRITE-02) |
| Stable Audio 3 Small SFX | Stability AI (UK) | `stable_audio_3_small_sfx.safetensors` (model card base model: `stabilityai/stable-audio-3-small-sfx-base`), with the text encoder `t5gemma_b_b_ul2.safetensors` | Locally, in ComfyUI 0.38.0 on my own computer | Stability AI Community License (free for research and non-commercial use; commercial use needs registration and is limited to under US $1M annual revenue). The bundled T5Gemma text encoder is under the Gemma Terms of Use | Terminal UI sound effects (SFX-TERMINAL-*) |

## Tools
| Tool | Purpose | License |
|---|---|---|
| Claude Code (Claude Opus 5.5) | Organizing documents, translation, reading ComfyUI metadata, image conversion and thumbnails, asset log | Anthropic terms |
| ChatGPT (text) | Turning my design decisions into prompts, consistency rules, and production notes; for the sound effects, explaining sound-design styles and terms, and converting the prompts I wrote into phrasing the local audio model understands more easily | OpenAI Terms of Use |
| Codex (OpenAI); model recorded per row where known (GPT-6; GPT-6.2-sol for the first Delta X rows) | 2026-11-22: generated the pixel-art taskbar avatar (AVATAR-SPRITE-02) from my prompt AV1 and saved it into my working folder. Assignment 10 (2026-12-17 to 2026-12-21): drove my local Blender to build the test door and keypad lock models and their animations, the patrol drone idle animation and the Delta X visual study; made the run clip and the later walk and run revisions of the main character in copies of the Blender file (`xz_anim5.blend`, `xz_anim7.blend` to `xz_anim13.blend`) and exported `main_character.glb` from them; generated the backpack and Locke app icons with its built-in image tool (see the asset log rows) | OpenAI Terms of Use |
| ComfyUI 0.38.0 | Local front end for the image model and the audio model | GPL-3.0 |
| FFmpeg / ffprobe | Used by Claude to read the workflow ComfyUI embeds in each output FLAC (prompts, seeds, settings) | LGPL / GPL |
| Pillow (Python) | Converting the accepted image to PNG and making rejection thumbnails; for the avatar sprite (2026-11-22), Claude used it to compare the frames, draw the blink and re-lay the sheet | MIT-CMU (HPND) |
| Godot 4.7.2-stable | Engine | MIT |
| Godot 4.7.2-stable export templates (official, downloaded through the editor's Manage Export Templates, 2026-12-20) | Building the Windows release (Assignment 10, 2026-12-21): `--export-release` and `--export-pack` with the `Windows Desktop` preset; engine binaries, not assets | MIT |
| Blender 5.2.2 LTS (Windows, portable) | Building the 3D assets (driven by Claude through the MCP) and saving the `.blend` sources | GPL |
| MCP for Blender (community project) | Lets Claude Code run Python in my open Blender. Add-on version 1.8 (protocol 13); server started with `uvx blender-mcp`, telemetry off (`DISABLE_TELEMETRY=true`); server package `mcp-for-blender` 2.1.9 according to the uv cache (its tool list matches 2.1.9; not confirmed from the running process). Asset libraries (Poly Haven, Sketchfab, Poly Pizza) and generators (Hyper3D, Hunyuan3D, Tripo) are all off | MIT (`mcp-for-blender` package metadata; project ahujasid/blender-mcp) |

## Sourced textures (Assignment 5)
| Asset | Source | Author / role | Licence | Date checked | Used for |
|---|---|---|---|---|---|
| Metal041C, 1K-PNG (Color, Displacement, Roughness, NormalGL, NormalDX) | https://ambientcg.com/view?id=Metal041C | ambientCG, created and run by Lennart Demes (Germany); technique: Procedural | CC0 1.0 Universal | 2026-11-01 | The crate wear shader (`Color` as the rust colour, `Displacement` as the wear mask), the Step 4 generated-shader material, and the normal-map check calibration (GL/DX pair). Full credit in `godot/assets/shader/metal041c/ATTRIBUTION.md` |

Not AI-generated; no model, prompt or seed involved. The 3×1 hint-experiment PNG is written by code (see the hint-experiment script).

## External font (2026-11-25)
| Asset | Source | Author / role | Licence | Date checked | Used for |
|---|---|---|---|---|---|
| Noto Sans CJK SC Regular (`NotoSansCJKsc-Regular.otf`, Noto Sans CJK 2.004, 16,437,364 bytes, SHA-256 `2c76254f6fc379fddfce0a7e84fb5385bb135d3e399294f6eeb6680d0365b74b`) | https://github.com/notofonts/noto-cjk/raw/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Regular.otf (licence: `Sans/LICENSE` in the same repository) | The Noto / Source Han project led by Google and Adobe (USA); the glyphs were designed together with type foundries in Japan, Korea and China | SIL Open Font License 1.1 (the licence text is kept next to the font: `godot/computer_system/tablet_os/system/zi_ti_letter_type/LICENSE`) | 2026-11-25 | The default font of the tablet OS theme `computer_system/tablet_os/tablet_os_theme.tres`: the Chinese, Japanese, English and Russian text in every app on the tablet |

Not AI-generated; no model, prompt or seed involved. Claude downloaded it with curl from the address above at my request, and its size matches the one recorded on GitHub. Checked character by character in Godot: English 95/95, Russian А–я 64/64 (including Ё ё), hiragana 86/86, katakana 90/90, CJK Unified Ideographs 4E00–9FFF 20976/20992.

## Collaborators / playtesters
Playtesting: only me (the author); no one else has playtested this build.

## Human / AI contributions
- **Me:** every design decision (direction, outfit, materials, holster position, modular equipment, which drafts to accept or reject), the storyboard, and the concept.
- **ChatGPT:** produced image drafts from my descriptions, helped turn my decisions into prompts and documentation, and drafted the English text of the character sheet and change brief from our conversation.
- **ChenkinNoob-XL (ComfyUI):** produced early drafts from prompts I ran locally.
- **Sound effects (2026-10-09):** I built and operated the local Stable Audio 3 Small SFX workflow in ComfyUI, entered and adjusted the prompts and generation settings, generated multiple candidates, listened to the outputs, and made every accept/reject decision. I decided the sound language of the terminal: short electronic tones with radio-static / squelch texture, a lower, rounder cursor tone, and a short, higher error beep. I wrote the prompts; ChatGPT converted my wording into phrasing the local model understands more easily, and I used it to learn the relevant sound-design styles and terms (for example radio squelch, filtered radio static, RF interference). Stable Audio 3 Small SFX generated all the audio.
- **Claude Code (sound effects):** read the exact prompts, seeds, and settings back from the metadata of every ComfyUI audio output, matched the accepted files to their original outputs by checksum, and wrote the SFX rows of this log. Claude did not generate or edit any audio.
- **Claude Code:** merged the ChatGPT material with my storyboard and concept, found the prompts and seeds in the ComfyUI output metadata, made the thumbnails, and wrote this log. Claude did not generate any image; Claude did build 3D assets in code (see the ENV rows in the asset log).
- **Assignment 5, shaders (2026-10-29 to 2026-11-01):** I hand-wrote every line of `godot/shaders/pad_base_light.gdshader`, `godot/shaders/crate_wear.gdshader` and `godot/shaders/hint_experiment.gdshader` (except the `shader_type spatial;` line the editor's Empty template writes). Claude Code (Claude Opus 5.5) taught the syntax with differently named examples and checked each step; it did not edit these files. `godot/shaders/standard_generated.gdshader` was generated by the Godot 4.7.2 editor from a StandardMaterial3D (my editor actions); the English comments in it are mine. I made every design decision for the crate wear: the look, the texture set, every parameter's range and default, the two materials' values and why they differ, and the hint-experiment predictions (computed by hand).
- **Assignment 5, everything else:** Claude Code (Claude Opus 5.5) wrote the screen-glow driver helper `set_screen_lit()` and the tests (`tests/screen_glow_check.gd`, `tests/normal_map_check.gd`, whose curl function is copied from the assignment), the capture tool in `godot/debug/`, the hint-texture script `tools/make_hint_greys.gd`, the crate and hint materials, the hint-experiment scene, the Use External wiring, the texture import settings, and drafts of the CHANGE-BRIEF revisions, TEST-REPORT and FRICTIONAL, which I reviewed. A separate Claude Code session (Opus 5.5) drafted `CLAUDE.md` (prompt-1) and wrote the material audit `MATERIALS.md` and `tests/test_materials.gd` (prompt-3); both were committed unedited and corrected in separate commits.
- **Assignment 5, engine captures:** the crate and hint-experiment captures in `captures/hint/`, `captures/crate/` and `captures/crate-glint/` were taken by Claude Code (Opus 5.5) in my film-preparation session, with capture scripts run in a real window on a copy of the project; I looked at all of them (TEST-REPORT section 9). The screen-glow captures in `captures/screen_pad_*` came from the capture tool in `godot/debug/`, which I ran myself (F9). In LANGUAGE-NOTES, Claude only checked the line references and, at my request, added two passages to question 4, marked at the top of that file.

- **Assignment 6, particle effects (2026-11-07 to 2026-11-12):** I decided both effects, their jobs and intent, every prediction and every verdict, every tuning decision and every redesign value, and wrote the brief's intent from my own words. A separate Claude Code session (Opus 5.5), driven by my prompts and approvals, drafted `CLAUDE.md` (prompt-1), built Effect A and its configuration test and preview (prompt-2), wired it with the `landed` signal and its state test (prompt-3), proposed and made Effect A r1, built Effect B and its configuration test and preview (prompt-5), wired it with its listener and state test (prompt-5-wire), proposed and made Effect B r1, and wrote the cost script (prompt-7). Claude Code (Opus 5.5) in my main session prepared the prompts and approval texts from my decisions, reviewed and checked every agent result, added the fixed seeds, the preview's `hold` switch, the vsync key and the GPU helper, applied the Effect B redesign I asked for, kept the tests' expected values in line with the revised brief, read and compared the frame strips, found the generated shader's line references, and drafted and translated TUNING, TEST-REPORT, FRICTIONAL and the README, which I reviewed. I made the generated process shader in the editor and answered its question in my own words; the frame strips are Movie Maker captures I ran.
- **Assignment 6, textures:** none from outside. Both effects use `GradientTexture2D` resources defined in their scene files (a round soft dot and a thin ring), made by the agent from the brief; no image files, models or AI image generation are involved.

## Assignment 10 — labor separation and supervisory capacities

Assignment 10 was built in one interactive Claude Code session (2026-12-20 to 2026-12-21), with my confirmation at every step, and with Codex working on the main character's animation in parallel. Full records: `../FRICTIONAL.md` and, in this upload, `HANDOFF.md`, `TEST-REPORT.md` and `CHANGE-BRIEF.md`.

**What I decided, played, checked, changed or rejected**
- **Resource loop (design):** the base is the subway map; the player deploys from the `SouthLeft` tunnel through a map-selection screen into the raid map (the Assignment 9 drone test map), picks up materials while avoiding the patrol drone, opens the exit door with Locke on the tablet, waits 10 seconds in the extraction point to return to the base, and builds furniture with B. Building takes materials from the player and from every crate in the base; furniture can be dismantled. Bullets do not cause damage yet, because I have not designed the medical system.
- **Save rules (decided before any save code, in the CHANGE-BRIEF uploaded in `d8e86e95`):** saves happen only on departure, on extraction back to the base, every 10 minutes in the base, and when the window is closed in the base; never in the raid map. A version number is read first, a broken file is renamed to `.corrupt` and defaults are used, a save from a newer version is not read, and every file is written to a temporary file first and then renamed.
- **Start screen:** I asked for a start screen with the main character seated, the camera turning to the third-person view after Play. After playing it I rejected the platform-edge sitting pose and stand-up (ANIM-SIT-EDGE-01, ANIM-STAND-UP-01) as ugly and moved the character to the steps, standing straight up (ANIM-SIT-STEP-01, ANIM-STAND-UP-STEP-01); I also had the rail collisions removed so the player can step over the rails.
- **Parts crate:** playing, I found that dismantling furniture with a full backpack left extra parts, so I asked for a crate that appears where the furniture was dismantled: 2 × 2 cells on the floor, 10 × 100 cells inside, take-only, gone once it is empty, and saved (ENV-PARTSBOX-01).
- **Zero build costs:** every recipe's material counts set to 0 (the material kinds are kept).
- **Hands still while holding the tablet:** the free hand no longer swings while I hold the tablet.
- **Walking and running:** walk speed lowered to about 1.5 m/s with an alert walk; I returned the run and walk animations to Codex several times with my own feedback and accepted the `xz_anim13.blend` version.
- **Hand-played the editor build:** I found that the extraction point could not be recognised (a marker and a centred countdown were added), that the tablet made no sound, and that Locke should show every cycle so the player can check their reading. I also checked the drone, its model and animation, the character's model and animations, building every piece of furniture, the backpack, Locke, and picking up items with a full backpack.
- **Hand-played the exported Windows build** through a full loop; it behaved the same as in the editor. I declared the build **export-ready**.
- I wrote the five supervisory capacities below myself (2026-12-21).

**What Claude Code (Claude Opus 5.5) did:** wrote the code (backend gear data, map flow, extraction, building and dismantling, saves, start screen, parts crate, zero costs, extraction marker, tablet sounds, animation tree) and the tests; made the start-screen clips and the first walk clip in Blender with headless scripts and re-exported the main-character model, comparing the unchanged clips byte for byte; cut and converted the three tablet sounds to OGG; ran the full test suite twice after each work block and the cost scripts; built and checked the Windows export (`--export-release`, `--export-pack`, package contents, scene node counts, a test launch); drafted the CHANGE-BRIEF revisions, FRICTIONAL entries, HANDOFF, TEST-REPORT, PERFORMANCE and README for my review; and translated the uploaded documents into English.

**What Codex (OpenAI, GPT-6) did:** made the run clip and the later walk and run revisions (`xz_anim5.blend`, `xz_anim7.blend` to `xz_anim13.blend`) and exported `main_character.glb` from them; it also built the test door and keypad lock models and animations, the drone idle animation, the backpack and Locke icons and the Delta X visual study (see the asset log).

**Stage reached:** export-ready Windows desktop build (I played the exported build through a full loop); not published publicly.

**The five supervisory capacities** (full text in `../FRICTIONAL.md`, section "Five Supervisory Capacities"):
- **PA — Plausibility Auditing:** on 2026-12-21 the first run animation passed every walk-animation test, but playing it I found four problems no test caught (legs bending backwards in side-view frames 6–8 and 15–17, legs still stepping in the air, the arm on the same side as the stepping leg swinging forward, the free hand swinging while holding the tablet), and kept sending the motion back until it looked like a living person.
- **PF — Problem Formulation:** on 2026-12-20, before any save code, I fixed the save rules in the CHANGE-BRIEF (uploaded in `d8e86e95`): saving only in the safe base and never in the raid keeps the sense of danger and means only the base and the player's own data are saved, not enemy positions, spawned items or each map's random door codes.
- **TO — Tool Orchestration:** I worked in ordered stages (baseline tests, resource loop, saves, building, start screen, export) and split the work between Claude (programming) and Codex (some code, models, animation); after Claude overwrote Codex's `xz_anim5.blend` (restored from a backup), I put more weight on recording progress for the next AI and on prompts that limit each AI's scope.
- **IJ — Interpretive Judgment:** on the night of 2026-12-21 I judged the platform-edge start pose ugly and too hard to animate well without motion capture, so I moved the character to the steps where standing up looks natural, and I removed the rail collisions because people step over rails instead of jumping them; no check could flag either.
- **EI — Executive Integration:** since Assignment 2 I have built every assignment into one game with the tablet as its core; in Assignment 10 the resource loop (base, raid with the drone, exit door unlocked on the tablet, building back at the base) joins the earlier layers, and I put it before story, factions and tasks because the core gameplay loop has to be proven first.

## Asset log

**About `design/` paths in this file:** they name files in my working folder. Most of them (concept images, prompt records, model sources, their notes) are not in this Assignment 10 upload; the copies the game uses are under `godot/`.

**Where the files are:** rows dated before 2026-10-12 (character images, rejected thumbnails, sound effects, tablet reference images, the Godot greybox) refer to files in `../../assignment-2/walker-survival-shooting/`. The 3D assets from 2026-10-12 on are in this folder under `design/item_resource/`, with their build code in `tools/blender/`.
One row per generation that was kept or seriously considered. Rejected outputs are kept as thumbnails in `design/rejected/`. Storyboard images are exempt from this log (confirmed with the professor). ComfyUI output `ComfyUI_00010_` was a storyboard test, so it is not listed.

**About the ChatGPT rows:** the prompts were written inside a ChatGPT conversation and were not saved separately, so I cannot give the exact prompts or a seed. ChatGPT does not expose seeds. The ChatGPT images in this repository were saved from the copies I pasted into Claude Code (WebP, 1448 × 1086) and converted to PNG without other changes.

**About the ComfyUI rows:** the prompts, seeds, and settings were read back from the workflow that ComfyUI embeds in each output PNG. They are exact. The full prompt texts are in the appendix below.

| Asset ID | Model & version | Prompt / negative / seed / size / settings | Outcome + reason | Edits | Where used |
|---|---|---|---|---|---|
| DRONE-PATROL-GLB-01 (2026-12-14) | Claude Code + Claude Opus 5.5 + Blender 5.2.2 (headless command line) | My original request (translated from the Chinese prompt that was used): "What's going on with your drone? Didn't I already give you the drone model?" Export script `tools/blender/export_drone_patrol.py`, input `design/item_resource/drone_patrol/drone_patrol_rotors_v04.blend`; only the `DronePatrol_Model` collection is exported (without the default cube, camera and light); GLB, Y up, modifiers applied, no animation exported; no prompt, seed or generative model | Accepted: a direct export of my existing v04 model, for use in the game; bounding box 0.981 × 0.8704 × 0.21 m (Blender X × Y × Z) | Mesh and materials unchanged; the rotor spin and the red-dot blink are Blender drivers, so they were not exported and will be made separately in Godot later; in the Godot scene the model is turned 180 degrees about Y so the nose faces -Z | `godot/assets/characters/patrol_drone/patrol_drone.glb`; `Visual/drone_model` in `res://characters/mechanical/patrol_drone/patrol_drone.tscn` |
| DRONE-PATROL-ROTOR-PREVIEW-01 (2026-12-13) | Codex (GPT-6; exact run version not disclosed) + Blender 5.2.2 LTS, running scripts through the local Blender MCP | My original request (translated from the Chinese prompt that was used): "OK. Next, make the four propellers spin, and leave the spin speed as an adjustable parameter too." Code and parameters in `tools/blender/add_drone_rotor_spin.py`; no negative prompt, seed or external generative model; four simple driver expressions on the rotors' local Z axes; one `rotor_rpm` property on the whole drone controls all four, preview default 120 RPM, neighbouring rotors turn in opposite directions and diagonal ones in the same direction | Made, awaiting my review; checked the four actual rotor angles at 0, 120 and 240 RPM, checked that the body and motors do not turn with them, and looked at how the blade direction changes over three consecutive frames | Added the shared speed property and the four rotor drivers on top of v03; meshes unchanged, still 21 meshes and 7 empties | `design/item_resource/drone_patrol/drone_patrol_rotors_v04.blend`; Blender art preview, not yet exported or wired into Godot |
| DRONE-PATROL-INDICATOR-01 (2026-12-13) | Codex (GPT-6; exact run version not disclosed) + Blender 5.2.2 LTS, running scripts through the local Blender MCP | My original request (translated from the Chinese prompt that was used): "OK. Next, make the blinking red dot in the centre of the lens, and leave the blink rhythm as an adjustable parameter." Code and all parameters in `tools/blender/add_drone_camera_indicator.py`; no negative prompt, seed or external generative model; a thin 16-segment cylinder with a radius of 0.18 × the lens radius; preview defaults: 1-second period, 0.5 lit fraction, strength 3, switch on; its own emissive material and simple driver expressions | Made, awaiting my review; actually checked the default blinking, a changed period, the switch and the brightness, and looked at one lit frame and one unlit frame | Added a separate red-dot mesh and material on top of v02, without changing the lens or gun materials; the new version has 21 meshes and 7 empties in total | `design/item_resource/drone_patrol/drone_patrol_indicator_v03.blend`; art preview, not yet wired into Godot; design note `design/enemies/drone-patrol-01.md` |
| DRONE-PATROL-BLOCKOUT-01 (2026-12-13) | Codex (GPT-6; exact run version not disclosed) + Blender 5.2.2 LTS; running the base-shape script through the local Blender MCP | My original request is recorded word for word in the 2026-12-13 drone-modelling entry of `design/enemies/FRICTIONAL.md`; reference DRONE-PATROL-CONCEPT-01; base script and geometry parameters in `tools/blender/build_drone_patrol_blockout.py`; no negative prompt, seed or external generative model; base mesh 448 vertices, 816 triangles (before bevelling); provisional bounding box about 0.97 × 0.75 × 0.21 m, not the final size | Base model still being adjusted; the concept image is accepted, the model is still awaiting review | Base colour blocks, a single-segment bevel on the body, and viewing angles; v02 adds two rigid empties, GunYaw and GunPitch, through `tools/blender/add_drone_gun_pivots.py`, with the existing meshes and the neutral pose unchanged; checked that they turn independently, then restored the neutral pose | `design/item_resource/drone_patrol/drone_patrol_blockout_v01.blend`; current hierarchy version `drone_patrol_gun_pivots_v02.blend` (20 meshes, 7 empties); not wired into Godot |
| DRONE-PATROL-CONCEPT-01 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Exact prompt and the initial output location under the same ID in `design/enemies/prompts-2026-12-12.md`; input `design/character/character-front.png`, used for the art style only; no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1536 × 1024 PNG; opaque background; size auto | Accepted by me on 2026-12-13 as the reference for a quadcopter drone that is easy for me to model; the concept image and its design-idea note are archived | No hand edits to the image; only the original was copied | `design/enemies/drone-patrol-01.png` and the `.md` of the same name; modelling reference, not yet in the game |
| ENEMY-HUMAN-CONCEPT-02 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Exact prompt and output location under the same ID in `design/enemies/prompts-2026-12-12.md`; inputs: the main character's `character-front.png` (art style) + `enemy-human-concept-01.png` (design); no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1024 × 1536 PNG; opaque background; size auto | Awaiting my review [to be confirmed]: the art style was unified again by referring directly to the main character's original image; not yet accepted or rejected | No hand edits to the image; generated only | Preview only in this round; the original is in the tool's default output folder, not placed in `refs` and not in the game |
| ENEMY-BIO-CONCEPT-02 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Exact prompt and output location under the same ID in `design/enemies/prompts-2026-12-12.md`; inputs: the main character's `character-front.png` (art style) + `enemy-bio-concept-01.png` (design); no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1086 × 1448 PNG; opaque background; size auto | Awaiting my review [to be confirmed]: less realistic skin detail; the mutation is shown through simplified facial features, outline and light and shade | No hand edits to the image; generated only | Preview only in this round; the original is in the tool's default output folder, not placed in `refs` and not in the game |
| ENEMY-MECH-CONCEPT-02 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Exact prompt and output location under the same ID in `design/enemies/prompts-2026-12-12.md`; inputs: the main character's `character-front.png` (art style) + `enemy-mech-concept-01.png` (design); no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1536 × 1024 PNG; opaque background; size auto | Awaiting my review [to be confirmed]: keeps the four-legged mechanical candidate structure, switched to 2D lines and colour blocks that match the main character | No hand edits to the image; generated only | Preview only in this round; the original is in the tool's default output folder, not placed in `refs` and not in the game |
| ENEMY-HUMAN-CONCEPT-01 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Full original prompt under the same ID in `design/enemies/prompts-2026-12-12.md`; no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1024 × 1536 PNG; opaque background; no reference image; size auto | Awaiting my review [to be confirmed]; for comparing the human enemy's look and the shared material treatment; not yet accepted or rejected | No image edits; only the original was copied | `design/enemies/enemy-human-concept-01.png`; look discussion, not in the game |
| ENEMY-BIO-CONCEPT-01 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Full original prompt under the same ID in `design/enemies/prompts-2026-12-12.md`; no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1199 × 1312 PNG; opaque background; no reference image; size auto | Awaiting my review [to be confirmed]; explores a mutation that clearly keeps its human origin; the face is more realistic than the human candidate, and the style consistency still needs review | No image edits; only the original was copied | `design/enemies/enemy-bio-concept-01.png`; look discussion, not in the game |
| ENEMY-MECH-CONCEPT-01 (2026-12-12) | OpenAI built-in image_gen; exact version not disclosed | Full original prompt under the same ID in `design/enemies/prompts-2026-12-12.md`; no separate negative prompt, the exclusions are in the prompt text; seed not disclosed; 1536 × 1024 PNG; opaque background; no reference image; size auto | Awaiting my review [to be confirmed]; the four-legged industrial guard robot is only a look candidate; its structure and weapons are not decided yet | No image edits; only the original was copied | `design/enemies/enemy-mech-concept-01.png`; look discussion, not in the game |
| CHAR-REF-00 (ComfyUI `00001`–`00009`, 2026-10-03) | ChenkinNoob-XL V0.5, local ComfyUI | Prompt P1 / negative N1 (appendix). Seeds 123456789, 997100846826920, 103334578739299, 309410215482627, 862291194226693, 7355608 (`00006`–`00009` are four identical re-runs of seed 7355608). 832 × 1216, 28 steps, CFG 5.5, euler_ancestral, normal scheduler | Rejected. Early single front-view exploration before the design existed (blonde or red hair, trousers or leggings instead of a skirt, gear built into the outfit). Some show the glossy, leggings-like lower body that led to design change 1 in `CHANGE-BRIEF.md`; my next prompts added "glossy fabric, shiny pants, latex, pvc …" to the negative prompt | None | `design/rejected/char-ref-00-comfyui-front-view-contact.png` |
| CHAR-REF-01 | ChatGPT image generation | Prompt not saved | Rejected. Plate carrier and pouches built into the character, a thigh holster, and decorative emblems. These led to design changes 3, 4, and 5 (holster to the right waist, no emblems, modular armor) | None | `design/rejected/char-ref-01-plate-carrier.png` |
| CHAR-REF-02 (ComfyUI `00011`–`00014`, 2026-10-06 to 10-07) | ChenkinNoob-XL V0.5, local ComfyUI | `00011`: prompt P2 / negative N2, seed 7355608. `00012`: prompt P3 / negative N3, seed 7355608. `00013` and `00014` (identical): P3 / N3, seed 5590904490. All 1664 × 1024, 28 steps, CFG 5.5, euler_ancestral, normal scheduler | Rejected; the results were far from what I wanted. `00011` came out with a 3D-render look rather than an anime design sheet, so I added "photorealistic, 3d render, cgi …" to the negative prompt (N3). `00012` and `00013` still built the plate carrier and thigh holsters into the character | None | `design/rejected/char-ref-02-comfyui-turnaround-contact.png` |
| CHAR-REF-03 | ChatGPT image generation | Prompt not saved | Rejected. From the back, the coat looks tucked into the skirt (design change 2); the holster sits on the belt outside the coat; cross emblems are still there | None | `design/rejected/char-ref-03-belt-outside-coat.png` |
| CHAR-REF-04 | ChatGPT image generation | Prompt not saved | Rejected / superseded. The coat construction is right, but there is no three-quarter view (design change 6) and there are still emblems and sheet decoration | None | `design/rejected/char-ref-04-no-three-quarter.png` |
| CHAR-TURN | ChatGPT image generation | Prompt not saved | Accepted. Front / three-quarter / side / back on one baseline, coat outside the skirt, holster hidden, matte materials, no emblems. Still open: no height bar yet. The X-shaped hair clip stays; the choker does not fit the design (`CHARACTER-SHEET.md`, revision history) | None to the image (WebP → PNG conversion only). The choker will be removed when the 3D model is built | `design/character/turnaround.png`; reference for every pose and the 3D model |
| TABLET-REF-01 to TABLET-REF-04 (2026-10-08) | ChatGPT image generation | Prompt not saved | Accepted as design references for the rugged military tablet (PROP-TABLET) | None to the images | `design/pad/tablet-ref-01.png` to `tablet-ref-04.png` (renamed from the ChatGPT download names, in time order: 20:36:53, 20:36:54, 20:36:55, 20:38:37); reference for PROP-TABLET |
| CHAR-VIEW-01 (2026-10-09) | ChatGPT image generation | Prompt not saved | Accepted as references: separate full-body views of the main character (front, back, left side, right side, three-quarter), 793 × 1983 | None to the images | `design/character/character-front.png`, `character-back.png`, `character-side.png`, `character-side-right.png`, `character-three-quarter.png`; reference for the 3D model |
| CHAR-VIEW-APOSE-01 (2026-10-09) | ChatGPT image generation | Prompt not saved | Accepted as references: A-pose versions of the front, back, left side, and right side views, 948 × 1659 | None to the images | `design/character/character-front-Apose.png`, `character-back-Apose.png`, `character-side-Apose.png`, `character-side-right-Apose.png`; reference for the 3D model |
| ENV-SEAT-TEST-01 (`test_chair.glb`, 2026-10-07) | Claude Code (Claude Opus 5.5) + Blender via the Blender MCP | Prompt: my request in Claude Code to test the Blender workflow with a simple low-poly chair (not saved verbatim). Built by Claude in Blender Python from basic shapes, exported as GLB. About 0.44 × 0.9 × 0.42 m | Kept for testing. It shows the Blender → Godot route works; the final start-menu seat is still undecided (chair, sofa, or something else) | None | `godot/assets/furniture/test_chair.glb`; placed against the back wall in `base.tscn` (panels 1–2) |
| ENV-BASE-01 (`base.tscn`, 2026-10-08) | Claude Code (Claude Opus 5.5), writing the Godot scene file | Prompt (my words, 2026-10-08, typed in Chinese; English translation): "Never mind, you build it for me. Remember to write the changes into the md files; so far you have already generated a bench with AI. Generate the terrain too. I have already done a little, so you should only need to do some more" (earlier I had asked for four walls, a ceiling, a floor, and a staircase). Godot CSG: room 16 × 10 m, interior height 3 m; 6 steps of 0.2 m × 0.3 m up to a 1.2 m platform; invisible sloped collision box over the steps; two OmniLight3D (color 0.78/0.86/1.0, energy 1.5, range 8); dark cool ambient light | Accepted as the greybox. I built the floor and the left and right walls myself; Claude added the front and back walls, the ceiling, the stairs, the lights, and a preview camera. A headless raycast confirmed the ramp matches the step edges | None yet | `godot/base.tscn` (panels 1–4) |

| SFX-TERMINAL-POWER-ON-V01 (ComfyUI audio `00001`–`00015`, 2026-10-09) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A1 / negative A1 (audio appendix). 8 steps, CFG 1.0, lcm sampler, simple scheduler. 5.0 s: seed 5590904490 (`00001` batch 1; `00002`–`00005` batch 2), seed 77853657847881 (`00006`–`00007`). 1.0 s, batch 2: seeds 259122829178303, 509266827886360, 927952609724058, 757154208632985 (`00008`–`00015`) | Rejected. Too sharp and explosive, like an electronic transient; it lacked the clear single confirmation beep and the military communications texture I wanted | None | Not used |
| SFX-TERMINAL-POWER-ON-V02 (`00016`–`00033`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A2 / negative A2 (`00016`–`00031`); A3 = the same positive with an empty negative (`00032`–`00033`). 12 steps, CFG 1.0, lcm, simple, batch 2. 1.0 s: seeds 235893070620272, 577646660658064. 1.5 s: seeds 996386811226278, 944620719990344, 235530507217038, 571837257118318, 208013081214778, 1145141919810; A3 seed 651287091042509. `00028`–`00033` were saved as MP3 (kept out of git) | Rejected. These were rerolls (new seeds or slightly different length settings); none of them gave a result I was satisfied with. After this I changed the design to one clear single beep layered with short radio static | None | Not used |
| SFX-TERMINAL-POWER-ON-V03 (`00034`–`00043`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A4 / negative A4. 12 steps, CFG 1.0, lcm, simple, batch 2. Seed 488893752963761 at 1.5 s (`00034`–`00035`, MP3); seed 1145141919810 at 1.5 s, 2.1 s, 2.5 s, 2.3 s (`00036`–`00043`) | **Accepted: `00042`** (seed 1145141919810, 2.3 s). The clear single beep combined with short radio-static / squelch texture matched the rugged military-terminal sound I wanted. The other outputs in this group were rerolls: I changed the seed or the length only to get new variations. The prompt fixes the sound at about 1 second, so the rest of each file is silence and the length setting does not change the sound itself | None. `00042` was copied and renamed; it is byte-identical to the ComfyUI output (checked by MD5). **2026-12-21:** the game copy is an OGG made by Claude with ffmpeg: cut to 1.20 s with a 0.05 s fade-out, Vorbis q6, 44.1 kHz stereo (the sound ends at about 1.14 s; the silence after it and a small click at 2.27–2.41 s are cut, as with the gunshot) | `design/sfx_sound/sfx_power_on.flac` (original); `godot/assets/audio/sfx_tablet_power_on.ogg`; wired into the game on 2026-12-21: plays when the tablet is taken out (stowed → one hand or two hands), from `TabletSounds` on the tablet in `humanoid.tscn` |
| SFX-TERMINAL-POWER-OFF-V01 (`00044`–`00045`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A5 / negative A5 (the power-on prompt plus a descending shutdown tone, a relay-like cutoff click, and a fading noise tail; "rising startup tone" and "positive confirmation chime" added to the negative). Seed 1145141919810, 2.3 s, 12 steps, CFG 1.0, lcm, simple, batch 2 | **Accepted: `00044`**. It stays in the same sound family as power-on. Nothing special about the choice: I was satisfied with it when I listened. `00045` was not chosen | None (byte-identical copy). **2026-12-21:** game OGG by Claude with ffmpeg: cut to 1.10 s with a 0.05 s fade-out, Vorbis q6, 44.1 kHz stereo (the sound ends at about 1.03 s; the click at 2.27 s is cut) | `design/sfx_sound/sfx_power_off.flac` (original); `godot/assets/audio/sfx_tablet_power_off.ogg`; wired in on 2026-12-21: plays when the tablet is put away |
| SFX-TERMINAL-CURSOR-V01 (`00046`–`00051`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A6 / negative A6 (a single beep around 1 kHz). 1.0 s, 12 steps, CFG 1.0, lcm, simple, batch 2. Seeds 1145141919810, 1145141919811, 942603389476194 | Rejected. Too sharp. I changed the cursor toward a lower, rounder "doo" tone | None | Not used |
| SFX-TERMINAL-CURSOR-V02 (`00052`–`00069`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A7 (main tone 500–600 Hz, `00052`–`00067`) and A8 (300–400 Hz, `00068`–`00069`); negative A7 for both. 12 steps, CFG 1.0, lcm, simple, batch 2. A7: seed 305189683949811 at 1.0 s; 738136524913167 at 1.1 s; 1145141919810 at 1.1, 1.5, 2.0, 1.0 s; 7355608 at 1.0 s (twice). A8: seed 7355608 at 1.0 s | Rejected. These were rerolls (new seeds or slightly different length settings); none of them gave a result I was satisfied with. I lowered the target frequency step by step | None | Not used |
| SFX-TERMINAL-CURSOR-V03 (`00070`–`00073`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A9 (main tone 100–200 Hz, `00070`–`00071`) and A10 (700–800 Hz, `00072`–`00073`); negative A7. Seed 7355608, 1.0 s, 12 steps, CFG 1.0, lcm, simple, batch 2 | **Accepted: `00070`** (A9). A low, short, rounded navigation tone. A10 (700–800 Hz) did not sound much different, so I did not use it | None (byte-identical copy). **2026-12-21:** game OGG by Claude with ffmpeg: cut to 0.25 s with a 0.05 s fade-out, Vorbis q6, 44.1 kHz stereo (the sound ends at about 0.19 s; the click at 0.93–1.11 s is cut) | `design/sfx_sound/sfx_botton_press.flac` (original); `godot/assets/audio/sfx_tablet_button.ogg`; wired in on 2026-12-21: plays when a left click lands on the tablet screen |
| SFX-TERMINAL-ERROR-V01 (`00074`–`00075`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A11 / negative A11 (a 400–500 Hz buzzer; the prompt included "controlled amplitude flutter"). Seed 7355608, 1.0 s, 12 steps, CFG 1.0, lcm, simple, batch 2 | Rejected. Multiple repeated / tremolo-like tones instead of one sound | None | Not used |
| SFX-TERMINAL-ERROR-V02 (`00076`–`00077`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A12 / negative A12 (one steady unmodulated tone, 400–500 Hz; tremolo, flutter, and pulsing added to the negative). Seed 7355608, 1.0 s, same settings | Rejected. It still had modulation and was too low-pitched | None | Not used |
| SFX-TERMINAL-ERROR-V03 (`00078`–`00081`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A13 / negative A13 (one steady tone at 1100–1300 Hz with radio static only before and after the tone). Seed 7355608, 1.4 s (`00078`–`00079`) and 1.0 s (`00080`–`00081`), same settings | Rejected. These were rerolls (new seeds or slightly different length settings); none of them gave a result I was satisfied with. | None | Not used |
| SFX-TERMINAL-ERROR-V04 (`00082`–`00101`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt A14 / negative A14 (a short "di" beep at 1500–1800 Hz, `00082`–`00099`); A15 = A14 without the radio-static lines (`00100`–`00101`, negative A14). 12 steps, CFG 1.0, lcm, simple, batch 2. A14: seed 7355608 at 1.0 s and 2.0 s; 285761072807263, 904440903178430, 862408537462408 at 2.0 s; 1006023025527340 and 1145141919810 at 2.3 s; 1145141919810 at 1.0 s. A15: seed 1145141919810, 1.0 s | Rejected. These were rerolls (new seeds or slightly different length settings); none of them gave a result I was satisfied with. | None | Not used |
| SFX-TERMINAL-ERROR-V05 (`00102`–`00127`) | Stable Audio 3 Small SFX, local ComfyUI | Shortened prompts A16–A22 (most descriptors removed). A16: negative A14; A17, A18: empty negative; A19–A21: a negative prompt I typed in Chinese (meaning "no multiple sounds, generate only one sound"), in A20 also put in the positive; A22: "only one "doo" sound". 12 steps, CFG 1.0, lcm, simple, batch 2. Seeds: 1145141919810 at 1.0 s (`00102`–`00109`); 587941498300204, 215261150479133 at 1.0 s; 88724730495980, 678896230871315, 257384963511168, 448773839510089, 470401036591599, 798649151585538, 738089384662078 at 1.5 s | Rejected. These were rerolls (new seeds or slightly different length settings); none of them gave a result I was satisfied with. | None | Not used |
| SFX-TERMINAL-ERROR-V06 (`00128`–`00155`) | Stable Audio 3 Small SFX, local ComfyUI | Short prompts A23–A29: "only one "di" sound", "sound should be sharp" (written "shape" in A23–A28), with negative "too much noise" / "too many noise" / "not too many noise" or empty; A28–A29 drop "rugged". 12 steps, CFG 1.0, lcm, simple, batch 2. Seeds: 466319066964929, 279049298745973, 970110798572635 at 1.5 s; 18306444387625 at 1.0 s; 834953178313426 at 1.5 s; 410128869009758 at 1.5 s and 1.0 s; 912311214866240 at 1.0 s; 907642672243603 at 1.0, 1.6, 1.2 s | Rejected. These were rerolls (new seeds or slightly different length settings); none of them gave a result I was satisfied with. | None | Not used |
| SFX-TERMINAL-ERROR-V07 (`00156`–`00161`) | Stable Audio 3 Small SFX, local ComfyUI | Prompts A30 ("tones go high to low") and A31 ("frequency go high to low"), negative "too much noise". Seed 907642672243603, 1.2 s, 12 steps, CFG 1.0, lcm, simple, batch 2 | Current direction, not final: a single, short, higher-pitched "di" with no modulation. No output chosen yet | None | Not used yet |
| PROP-TABLET-01 (`Pad_model.blend`, 2026-10-12) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompts (my words, typed in Chinese; English translation): "Blender is open; make me a tablet, reference images: `design/pad`. Block it out with cubes; a greybox is enough. Because it is made from cubes, you can lose some detail." Claude built 21 bevelled boxes joined into one mesh, 0.242 × 0.028 × 0.162 m, one light-grey material. Then: "The shape is fine, but it is hard to tell the front from the back. Use dark green and black for the shell, and one large black area for the screen." Claude rebuilt it with three materials (green shell, black bumpers and strips, slightly glossy black screen). 804 triangles. Code: `tools/blender/build_tablet.py` calls 1–2 | Shape and colours accepted. Superseded by PROP-TABLET-02 because 804 triangles is over the course limit of 500 | I saved the `.blend` myself in Blender | `design/item_resource/tablet/Pad_model.blend` (moved from `design/pad/` on 2026-10-15) |
| PROP-TABLET-02 (`tablet.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompt (my words, typed in Chinese; English translation): "Both assets need fewer faces; get them down to 500 first. The tablet's origin stays where it is as long as it doesn't affect holding it in the hand. … Put each asset under `design/item_resource`, each in its own folder; move the earlier two there too (make sure they are files Godot can use, i.e. the .blend and the final export)." Same parts, sizes and colours as PROP-TABLET-01; only the body and the four corner bumpers keep a bevel. 388 triangles, origin at the geometric centre, scale 1, exported as GLB with +Y up. Code: `tools/blender/build_tablet.py` call 3 | **Accepted** (my decision, 2026-10-15). I am happy with this version, so I keep its 21 shapes even though that is over the course limit of 6. I looked at it in `base.tscn` in Godot (2026-10-15): it reads as what it is at a glance and its size looks right next to the other assets. Its scale next to a person is not confirmed yet, because there is no character model; I lifted it into the air and tilted it in the scene to look at it. | None yet | `design/item_resource/tablet/tablet.blend`, `tablet.glb`; not yet copied into the Godot project |
| PROP-TABLET-03 (`tablet.glb`, 2026-11-22) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, **script route** (headless) | Prompt (my words, typed in Chinese; English translation), with a screenshot of the in-game tablet with the corners circled: "Look at the places I circled in red: they cover part of the screen. Change their model now, ideally by just deleting the part that covers the screen (not deleting a whole block, but making the original simple box a bit more complex, e.g. just remove the small piece that covers the screen and make the black block an irregular block). Only change the model; we don't touch the software." Claude rebuilt the tablet with the call 3 code and cut a notch out of the front of each of the four black corner bumpers where it sat in front of the screen (boolean DIFFERENCE with the screen rectangle grown by 1 mm, from the front of the tablet back to the screen surface, applied to the bumpers only). Same size (0.242 × 0.028 × 0.162 m), colours and origin. 388 → 444 triangles. Code: `tools/blender/build_tablet.py` call 4 | **Accepted** (my decision, 2026-11-23): "OK, change it to accepted", after seeing the in-game view and a before/after render of the corner (the notch is about 9 × 13 mm per corner; the bumpers keep their outer shape) | None | `design/item_resource/tablet/tablet.blend`, `tablet.glb` (overwritten; PROP-TABLET-02 is in git history), copied to `godot/assets/props/tablet.glb` |
| ENV-SEAT-01 (`chair.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Same request as PROP-TABLET-02, plus (English translation): "The chair is the one for the start menu; I am going to use it." Claude re-ran the exact 2026-10-07 code (ENV-SEAT-TEST-01), renamed the object to `Chair`, saved a `.blend` for the first time and exported a GLB. 0.44 × 0.42 × 0.90 m, seat 0.45 m, 108 triangles, origin at the bottom centre. Code: `tools/blender/build_chair.py` call 4 | Accepted as the start-menu seat (my decision, 2026-10-15). Still 9 boxes, over the course limit of 6 shapes | None | `design/item_resource/chair/chair.blend`, `chair.glb`. `base.tscn` still uses the identical `assets/furniture/test_chair.glb` |
| ENV-SEAT-02 (`chair.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, **script route** (headless; the MCP connection had dropped) | Prompt (my words, typed in Chinese; English translation): "Change the chair; I am happy with the tablet, so don't change it." Claude cut the chair from 9 boxes to the course limit of 6: removed the two stretchers and merged the two backrest slats into one backrest board (z 0.585–0.855 m). Same size (0.44 × 0.42 × 0.90 m), colour and origin. 72 triangles. Code: `tools/blender/build_chair.py` call 5 | **Accepted** (my decision, 2026-10-15). I looked at it in `base.tscn` in Godot (2026-10-15): it reads as what it is at a glance and its size looks right next to the other assets. Its scale next to a person is not confirmed yet, because there is no character model. | None | `design/item_resource/chair/chair.blend`, `chair.glb`; copied to `godot/assets/furniture/chair.glb` and placed in `base.tscn` (replaces `test_chair.glb` there) |
| CRATE-LONG-01 ("large crate", `crate_long.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompt (my words, typed in Chinese; English translation): "The third asset is a crate. The crate has to open and close, ideally with an open/close animation. It should be a military-style weapon crate; make one cuboid and one cube." I asked for one cuboid and one cube; the military green follows the colour direction I had already set for the tablet. Claude set the exact numbers from that: 1.20 × 0.50 × 0.40 m (lid 0.08 m, walls 0.02 m), matte olive drab shell (linear RGB 0.055, 0.065, 0.030), dark hardware (0.018, 0.018, 0.020). 6 shapes: hollow body (cube with the top removed + Solidify), lid, 2 end handles, 2 front latches. Lid origin on the back hinge; actions `open` (0° → −100° about X) and `close`, 15 frames at 24 fps. 88 triangles. Code: `tools/blender/build_crate_long.py` | Superseded by CRATE-LONG-02 (wrong size: I wanted the long crate to be twice the cube's length, 1.0 × 0.5 m) | None | Replaced; the files in `design/item_resource/crate_long/` are now CRATE-LONG-02 |
| CRATE-CUBE-01 ("small crate", `crate_cube.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Same prompt and same build as CRATE-LONG-01; the cube version, 0.50 × 0.50 × 0.50 m. 88 triangles. Code: `tools/blender/build_crate_cube.py` | Superseded by CRATE-CUBE-02 (the handles and latches made the footprint 0.56 × 0.515 m, off the 0.1 m grid) | None | Replaced; the files in `design/item_resource/crate_cube/` are now CRATE-CUBE-02 |
| CRATE-LONG-02 ("large crate", `big_box`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompt (my words, typed in Chinese; English translation): "So the crate sizes have to change too. The rectangular crate should be twice as long as the square one. Also, since the square crate is 0.5, from now on every 0.1 is one grid cell; I need to set the number of cells for the length and width of buildings, so that a grid-aligned furniture system is easy to make. Likewise, the rectangular crate should become 1 × 0.5 (length × width)." Claude rebuilt it at 1.0 × 0.5 × 0.4 m with the handles and latches inside that footprint (the body shrinks by what sticks out), so the closed crate is exactly 10 × 5 cells. Same parts, colours, lid hinge and `open` / `close` animations as CRATE-LONG-01. 88 triangles. Code: `tools/blender/build_crate_long.py` call 3 | Superseded by CRATE-LONG-03 (same size; handles and latches moved to match my small-crate edit) | None | Replaced by CRATE-LONG-03; a furniture item the player will be able to build in the base (furniture `big_box`, footprint 10 × 5 cells; storage 20 × 10) |
| CRATE-CUBE-02 ("small crate", `small_box`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Same prompt and same build as CRATE-LONG-02, at 0.5 × 0.5 × 0.5 m, exactly 5 × 5 cells. 88 triangles. Code: `tools/blender/build_crate_cube.py` call 2 | **Accepted after my own edit** (my decision, 2026-10-15). I looked at it in `base.tscn` in Godot (2026-10-15): it reads as what it is at a glance and its size looks right next to the other assets. Its scale next to a person is not confirmed yet, because there is no character model. | **My hand edit in Blender (2026-10-15):** in Edit Mode I moved the two front latches up so each sits half on the lid and half on the body, so it reads as a latch that locks the lid; and I moved both end handles up (centre now 0.048 m below the body rim), because a crate carried by handles near the top has a lower centre of gravity. Saved and exported the GLB myself. Measured afterwards (headless Blender): latches z 0.396–0.454 m; left latch centre x −0.123, right +0.121; the right latch is 0.10 m deep (y −0.250 to −0.148) instead of 0.015 m, so it reaches into the lid and the inside of the box. My first fix did not reach the saved files: when Claude measured them later the right latch was still 0.10 m deep. On my second try I deleted the right latch and duplicated the left one (Shift+D), then saved and exported. Measured after that: both latches 0.015 m deep and at the same height (z 0.397–0.454 m); the right latch centre is at x +0.129 against −0.123 on the left (6 mm off; fine for the design, so I kept it); and the duplicate had left two identical latches on top of each other on the left, which Claude deleted at my request (`tools/blender/build_crate_cube.py` call 3, headless). 88 triangles, 6 shapes again | `design/item_resource/crate_cube/crate_cube.blend`, `crate_cube.glb`; furniture `small_box`, footprint 5 × 5 cells; storage 10 × 10 |
| CRATE-LONG-03 ("large crate", `big_box`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, **script route** (headless Blender run by Claude, not the MCP) | Prompt (my words, typed in Chinese; English translation): "I changed the latch positions: I raised them to about half on the lid and half on the base, so everyone can tell it is a latch that locks the lid. I also moved the handles on both sides up, so in theory they suit carrying better (the crate's centre of gravity is lower when carried). Also change the big crate the same way." Claude copied the intent of my small-crate edit into the CRATE-LONG-02 code: handles centred 0.048 m below the body rim (z 0.257–0.287), latches 0.06 × 0.015 × 0.07 m centred on the lid/body seam (z 0.285–0.355), x ±0.282, symmetric. Footprint still 1.0 × 0.5 × 0.4 m, 88 triangles, `open` / `close` animations checked in Godot. Code: `tools/blender/build_crate_long.py` call 4 | **Accepted** (my decision, 2026-10-15). I looked at it in `base.tscn` in Godot (2026-10-15): it reads as what it is at a glance and its size looks right next to the other assets. Its scale next to a person is not confirmed yet, because there is no character model. | None | `design/item_resource/crate_long/crate_long.blend`, `crate_long.glb` (replaces CRATE-LONG-02) |
| COMPUTER-DESK-01 (`computer_desk.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompt (my words, typed in Chinese; English translation): "New content: I want to make desks, ideally a computer desk; this desk will be tied to the game's computer gameplay. 15 cells long, 5 cells wide. Then also make an L-shaped desk: first a desk 15 long and 5 wide, then a perpendicular desktop, roughly 5–10 cells long." Then I answered Claude's three questions: desktop height 0.7 m; the computer-desk feature is a monitor riser; colours dark-grey metal with dark parts. Built: 1.5 × 0.5 m footprint (15 × 5 cells), desktop 0.70 m (0.03 m thick), 4 square legs 0.04 m flush with the corners, monitor riser 1.2 × 0.22 × 0.08 m along the back (overall height 0.78 m). 6 shapes, 72 triangles, origin at the bottom centre, front (player side) is −Y in Blender. Materials `Desk_DarkGreyMetal`, `Desk_Dark`. Code: `tools/blender/build_computer_desk.py` | **Accepted** (my decision, 2026-10-15). I looked at it in `base.tscn` in Godot (2026-10-15): it reads as what it is at a glance and its size looks right next to the other assets. Its scale next to a person is not confirmed yet, because there is no character model. | None yet | `design/item_resource/computer_desk/computer_desk.blend`, `computer_desk.glb`; furniture for the base, tied to the computer gameplay |
| COMPUTER-DESK-L-01 (`computer_desk_l.glb`, 2026-10-15) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Same prompt and answers as COMPUTER-DESK-01. Claude chose the return length: 10 cells along its long side including the corner (5 cells beyond the main desk), so the footprint is 1.5 × 1.0 m (15 × 10 cells). Main desk 15 × 5 along the back, return 5 × 5 at the right end toward the front. To stay within 6 shapes: 2 desktops, a side panel at the left end, a side panel at the return's end, one leg at the back-right corner, and the same monitor riser. 72 triangles, origin at the bottom centre of the footprint. Code: `tools/blender/build_computer_desk_l.py` | **Accepted** (my decision, 2026-10-15). I looked at it in `base.tscn` in Godot (2026-10-15): it reads as what it is at a glance and its size looks right next to the other assets. Its scale next to a person is not confirmed yet, because there is no character model. | None yet | `design/item_resource/computer_desk_l/computer_desk_l.blend`, `computer_desk_l.glb` |
| ENV-LIGHTSWITCH-01 (`light_switch.tscn`, 2026-11-08) | Claude Code (Claude Opus 5.5), writing the Godot scene file | Prompt (my words, 2026-11-08, typed in Chinese; English translation): "How do I draw it? You draw it for me." then "You do all of it; I will move it afterwards." (Earlier I had decided: a switch on the wall, walk up and press F; one switch for all ceiling lights; lights on at scene load; I place it in the editor.) I had created the scene file myself; Claude completed it in Godot primitives: a `Visual` node with a wall plate (BoxMesh 0.08 × 0.12 × 0.02 m) and a lever (BoxMesh 0.02 × 0.04 × 0.02 m, 0.02 m in front of the plate), and an `InteractArea` (Area3D, BoxShape3D 1.2 × 1.6 × 1.0 m, centred 0.5 m below and 0.5 m in front of the switch). Placed in `base.tscn` on the inside of the front wall at (2, 1.55, 4.49), facing into the room | Accepted as a placeholder (my decision, 2026-11-10); I confirmed the position (2, 1.55, 4.49). A headless check confirmed that pressing F inside the area toggles all three ceiling lights and does nothing from the spawn point | The plate was too hard to see, so at my request (2026-11-10) Claude gave it a near-black material (albedo 0.03, 0.03, 0.03); the lever keeps the default material | `godot/world/light_switch/light_switch.tscn`; instanced in `base.tscn`. It is the trigger for the A6 ambient-dust effect (lights on) |
| CHAR-MAIN-01 (`xz.blend`, the main character model and rig; received 2026-11-18) | **Not generated.** Commissioned: made for this project by a friend of mine, who saw the whole project and built the character from my character design (CHARACTER-SHEET) | None (not a model output) | Accepted; used with the maker's permission (my decision, 2026-11-18). Auto-Rig Pro rig, 68 deform bones, about 84k triangles; 0.316 m tall as delivered | Claude scaled the parent by ×5.0684 to 1.6 m in a working copy (`xz_anim.blend`, then `xz_anim2.blend` to `xz_anim5.blend`, now `xz_anim6.blend`) and added the `tablet` and `tablet_grip.l` / `tablet_grip.r` bones; `xz.blend` itself is untouched | The source files stay outside the repo in my resource folder (`xz.blend` is 35 MB, over the 25 MB limit); the game uses MAIN-CHAR-GLB-01 |
| ANIM-TABLET-RAISE-1H-DRAFT1 (action `tablet_raise_one_hand_draft1` in `xz_anim.blend`, 2026-11-21) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompts (my words, typed in Chinese; English translation): "I say how each animation goes, then you make it." "Do the one-handed tablet raise first." "Right. Then do it in Blender now, and play it directly in Blender. Do I need to put the tablet model into this Blender animation too?" I had not described the motion yet, so every value is Claude's draft. In a working copy of the commissioned model (`xz_anim.blend`; `xz.blend` untouched) Claude: scaled the model's parent ×5.0684 to 1.6 m; set the scene to 30 fps; imported the game's `tablet.glb` as a reference; added a deform bone `tablet` (the tablet follows it) and a grip bone `tablet_grip.l` that the left hand copies through a keyed Copy Transforms constraint. It keyed frames 0–20: reach and grip (4–6), lift (6–16), a small settle (16–20), head turning down 9–16 | Rejected (my decision, 2026-11-21): "The motion you made isn't very natural. How about I pose the end frame of holding the tablet one-handed, and you work out the animation in between?" | None | Not used. Thumbnail: `design/rejected/anim-raise-one-hand-draft1-2026-11-21-thumb.png` |
| ANIM-TABLET-RAISE-1H-01 (action `tablet_raise_one_hand` in `xz_anim.blend`; end pose `tablet_hold_one_hand`, 2026-11-21 to 11-22) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | **My part:** I posed the end frame myself in Blender (tablet position and rotation, where the hand holds it, elbow direction, head). Prompts (English translation): fingers, "Fix the fingers so it looks more natural: the thumb presses the tablet's edge while the other four fingers pinch the back panel. The fingers behind must not poke through so they show on the screen in front; some clipping is fine otherwise"; in-betweens, "Put [the eyes] back the way they were, then start working out the in-between animation." **Claude's part:** made the hand's grip offset a draggable controller and turned off the pose X-mirror (my right hand was moving with my left). Reset, hid and locked all eight `c_stretch_*` controllers after I accidentally stretched the upper arm by 21% with one. Posed the fingers by numerical search on the finger controllers; a mesh check found 0 back-finger vertices showing through the screen. Derived the in-betweens from a hip start pose to my end pose: reach 0–5, grip blends in 5–7, vertical lift 7–10, forward and rotate 10–16 (arc keys at 10 and 14), arrival at 16, an 8 mm overshoot at 18, settle at 20; head turns down 8–16. It moved the hip start position 7 cm forward and 5 cm up, because the grip was 0.417 m from the shoulder and the arm is 0.379 m long | **Accepted** (my decision, 2026-11-22): "Use your current numbers; write them into the phase table." I set the screen to light at frame 20 (the last frame), not 16 (CHANGE-BRIEF, Assignment 7) | My end pose (above). Not yet exported or wired into Godot; I said the hand will be revised later. **After A7 TUNING r2 (2026-11-22):** I posed a new stowed pose in Blender (the tablet upright on the left hip, turned 90° so the hand does not twist to reach it), keyed at frame 0 (it is also the clip `tablet_hold_hip`); Claude re-derived the in-between keys from it (reach on frame 5, lift 10, head turn 14, overshoot 18; course commit 42d6cc0d). Exported in `main_character.glb` (see MAIN-CHAR-GLB-01) | Used (2026-11-22, merged into my working project): state `raise_1h` of the `AnimationTree` in `godot/characters/human/humanoid/humanoid.tscn`; the one-handed hold is state `hold_1h`, the stowed pose state `hip` |
| ANIM-EYES-LOOK-01 (eye bones in `xz_anim.blend`, 2026-11-22) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompt (English translation): "Can the model's eyes move? I'd like the eyes to look at the tablet, for example." The irises are separate mesh islands. Claude re-weighted them to two new deform bones `eye.l` / `eye.r` (pivot 1.5 cm behind the iris). Each bone had a Damped Track to a target on the tablet screen and a Limit Rotation (down 25°, up 15°, sideways 30°) | Rejected and reverted (my decision, 2026-11-22): "Leave the eyes alone for now. Put them back the way they were." Claude deleted the bones and copied the irises' original weights back from a backup saved just before | Reverted | Not used. No thumbnail (a rig change, not an image) |
| ANIM-TABLET-HOLD-2H-01 (action `tablet_hold_two_hand` in `xz_anim2.blend`, 2026-11-22, after the A7 submission) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompts (my words, typed in Chinese; English translation): "Now make the two-handed tablet animation." "You must use the tablet's position when holding it with both hands in my project as the reference — my project, not the copy you made for this assignment." After Claude's first pose: "I changed some of it, but what you posed is very wrong, including the fingers pointing straight outwards. I can't edit it at all; both hands are twisted outwards. I need both hands gripping the tablet." "Your thumb is pinching right into the screen, which blocks the player's view. I asked you to pinch the bezel, not the screen." **My part:** I posed the final hold myself (tablet position and angle, both hands). **Claude's part:** the fingers and a right-hand grip bone `tablet_grip.r`, then matching Godot to Blender (the tablet was off-centre and tilted, and the thumbs differed in the game) | Claude's first pose rejected (my words above). The final pose **accepted** (my decision, 2026-11-22): "Now it's completely right." The animation's end pose is what other players will see; the player's own full-screen view comes from a separate tablet camera point (`TabletCameraPosition` in `player.tscn`, field of view 40°), not from moving the tablet | My own pose (above) | State `hold_2h` of the `AnimationTree` in `humanoid.tscn` |
| ANIM-TABLET-RAISE-2H-01 (action `tablet_raise_two_hand` in `xz_anim2.blend`, 2026-11-22, after the A7 submission) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP | Prompt (English translation): "Start making the two-handed raise." Claude worked out the in-betweens between my stowed pose and my two-handed hold (ANIM-TABLET-HOLD-2H-01). My feedback on the first version: "This clip has thirty frames. First, you actually copied the one-handed raise, so it feels jerky. Second, at frame thirty the character's right hand is under the tablet; it never moves onto the tablet, so it isn't gripping it." Then: "Not only wire it into the game; this time try to stop Godot from deleting those in-between frames you mentioned, the overshoot that makes the motion look natural." Final clip: frames 0–28 at 30 fps, the first 14 frames the same as the one-handed raise, in position on frame 24, an 8 mm overshoot on frame 26, settled on frame 28 | First version rejected (my words above). The final version **accepted** (my decision, 2026-11-22): "Fine, it looks good; merge all of this into the main project." | None | State `raise_2h` of the `AnimationTree` in `humanoid.tscn` (it starts from frame 0 when raised from the hip, or from the matching frame when switching from a one-handed raise, at most frame 16) |
| MAIN-CHAR-GLB-01 (`main_character.glb`, 2026-11-22; re-exported 2026-12-21) | No generative model: Blender 5.2.2 glTF export, run headless by Claude Code (Claude Opus 5.5) with `tools/blender/export_main_character.py` | Exported from `xz_anim2.blend` (CHAR-MAIN-01 with my and Claude's animation). Clips: `tablet_hold_hip`, `tablet_raise_one_hand`, `tablet_hold_one_hand`, `tablet_raise_two_hand`, `tablet_hold_two_hand`; none loop. **2026-12-20:** re-exported from `xz_anim3.blend` (a copy of `xz_anim2.blend` plus ANIM-SIT-EDGE-01 and ANIM-STAND-UP-01) with the two new clips added to the script's list; a byte comparison showed the five tablet clips unchanged. **2026-12-21:** re-exported from `xz_anim4.blend` (a copy of `xz_anim3.blend` plus ANIM-WALK-01) with `walk` added to the list; a byte comparison (MD5 of every channel's time and value data) showed all seven earlier clips unchanged, and the node count (74) and mesh count (4) unchanged. **2026-12-21 (later):** re-exported from `xz_anim6.blend` (a copy of Codex's `xz_anim5.blend`, which is `xz_anim4.blend` plus ANIM-RUN-01, with ANIM-SIT-STEP-01 and ANIM-STAND-UP-STEP-01 added); `sit_platform_edge` and `stand_up_from_edge` were taken out of the script's list, the two step clips put in their place and `run` added; the byte comparison showed the other six clips unchanged, 74 nodes and 4 meshes | Accepted (merged into my working project at my request, 2026-11-22) | In `main_character.glb.import` Claude turned off the keyframe optimizer of the `AnimationPlayer` (`nodes` → `PATH:AnimationPlayer` → `optimizer/enabled: false`), because Godot was deleting the overshoot frames. The textures beside the `.glb` are the ones Godot extracted on import | `godot/assets/characters/main_character/` (with an `ATTRIBUTION.md`); placed in `humanoid.tscn` under `Visual/human_model` **2026-12-21 revision:** Full headless export by Codex (GPT-6) using Blender 5.2.2 LTS, from xz_anim7.blend. Seven unaffected clips each retained all 207 time/value channel pairs byte-for-byte. The nine clips, 74 nodes, four meshes and five packed images are present. Final re-export on 2026-12-21 from xz_anim8.blend after the knee review: same seven clips identical, meshes and textures unchanged. **2026-12-21:** Fully re-exported xz_anim9.blend, backed up and compared against xz_anim8. Only run changed. The other eight clips each retained 207 channels with byte-identical times and values. Same 74 nodes and four meshes, identical geometry payloads and five embedded images. **2026-12-21:** Entire GLB exported from xz_anim10.blend after correcting arm timing. Eight clips, 1,656 time/value channels unchanged byte-for-byte; 74 nodes, 4 meshes and 5 embedded images verified. **2026-12-21:** Full re-export from xz_anim11.blend. Only walk and run changed; seven other clips retained 207 identical time/value channels each, with 74 nodes and four meshes. **2026-12-21:** Full export from xz_anim12.blend. Seven unaffected clips retained 1,449 byte-identical time/value channels. Verified 74 nodes, four meshes and five embedded images. **2026-12-21:** Codex exported all nine clips from xz_anim13.blend with Blender 5.2.2 LTS. The seven clips outside walk and run matched the pre-export backup byte for byte across all 1,449 time and value channel pairs. Verified 74 nodes, 4 meshes, skin bind matrices and 5 packed images. |
| ANIM-SIT-EDGE-01 (action `sit_platform_edge` in `xz_anim3.blend`, 2026-12-20) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, run headless with a Python script (no MCP session) | Prompt (my words, typed in Chinese; English translation): "We should also make a start screen. Remember how we described the start of the game? The start screen can be the main character sitting on a bench, or, if there is no bench, sitting on the platform so the legs can hang down naturally. That is my start screen; after pressing Play the camera turns to the third-person view and the character gets up from the platform." I then chose: sit on the platform edge with the legs hanging; Claude makes the animation in Blender. **Claude's part:** one-frame pose built from my stowed pose (`tablet_hold_hip`): hips lowered 0.736 m and moved back 0.104 m so the hip joint is 0.10 m above the platform and the thighs lie flat over the edge; feet IK hanging 0.23 m below the platform top; knee poles forward; hands resting on the thighs; spine and head slightly turned. Every channel of the stowed pose plus the 12 posed controllers is keyed | Accepted for play-testing (2026-12-20); checked by Claude with Workbench renders (front and side) and an in-game screenshot. **Rejected after play-testing (my decision, 2026-12-21):** replaced by ANIM-SIT-STEP-01 (see that row for my words) | None | No longer used: the action stays in `xz_anim3.blend` to `xz_anim6.blend` but is not exported since 2026-12-21 |
| ANIM-STAND-UP-01 (action `stand_up_from_edge` in `xz_anim3.blend`, frames 0–30 at 30 fps, 2026-12-20) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, run headless with a Python script | Same prompt as ANIM-SIT-EDGE-01; I chose about 1 second for the camera turn, with control right after. **Claude's part:** key frames 0 (sitting), 7 (hands planted behind the hips, slight lean back), 11 (feet lifted over the platform edge; added after the first render showed the feet cutting through the edge), 15 (feet planted where they stand at the end, knees up, leaning forward), 22 (hips rising, hands on the knees), 30 (the stowed pose exactly, so the state machine can switch to `hip` with no blend) | Accepted for play-testing (2026-12-20); checked with Workbench render strips (front and side) and in-game screenshots. **Rejected after play-testing (my decision, 2026-12-21):** I found the stand-up very ugly; replaced by ANIM-STAND-UP-STEP-01 | None | No longer used: kept in the `.blend` files, not exported since 2026-12-21 |
| ANIM-SIT-STEP-01 (action `sit_on_step` in `xz_anim6.blend`, one frame, 2026-12-21) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, run headless with a Python script (no MCP session) | Prompt (my words, typed in Chinese; English translation): "The pose of the main character sitting on the platform is too ugly, and the stand-up is very, very, very ugly, so don't sit on the platform any more: sit on the steps, the steps from the track up to the platform, the flight from the bottom step to the top one. And I want none of the rails to have collision any more [...] Change the pose from sitting on the platform to sitting on the steps; sit on the steps and then just stand straight up, that works too." **Claude's part:** chose the flight from the centre platform down to the right-hand track (the nearest to the spawn tunnel; steps 0.1 m high and 0.3 m deep). Seat two steps above the feet: hips lowered from my stowed pose (`tablet_hold_hip`) by 0.566 m and moved back 0.50 m so they rest on step 6; feet IK where they stand at the end of the stand-up, 3 cm lower (on step 8); knee poles forward and up; hands resting on the knees (placed from the measured knee position). Every channel of the stowed pose plus the 12 posed controllers is keyed | Accepted for play-testing (2026-12-21); checked by Claude with Workbench renders (front and side, with the step geometry rebuilt in the render scene) and in-game screenshots of the start screen | None yet | State `sit` of the `AnimationTree` in `humanoid.tscn`; the start screen seats the character at the base map's `TitleSeat` (moved to x 2, z 56.81 on the stairs, facing down them) |
| ANIM-STAND-UP-STEP-01 (action `stand_up_from_step` in `xz_anim6.blend`, frames 0–30 at 30 fps, 2026-12-21) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, run headless with a Python script | Same prompt as ANIM-SIT-STEP-01. **Claude's part:** the feet stay planted the whole time ("just stand straight up"): key frames 0 (sitting), 8 (leaning 24° forward, hands pressing on the knees), 15 (hips 25 cm forward and 5 cm up, off the step, leaning 36°), 22 (hips over the feet, rising), 30 (the stowed pose exactly, so the state machine switches to `hip` with no blend). Same length as ANIM-STAND-UP-01, so the start screen's 1-second camera turn is unchanged | Accepted for play-testing (2026-12-21); checked with Workbench render strips and in-game screenshots taken during the camera turn | None yet | State `stand_up` of the `AnimationTree` in `humanoid.tscn` |
| ANIM-WALK-01 (action `walk` in `xz_anim4.blend`, frames 0–30 at 30 fps = one 1-second loop, 2026-12-21) | Claude Code (Claude Opus 5.5) + Blender 5.2.2, run headless with a Python script | Prompt (English translation of my request): "Do these three: the drone audit, the walk animation, and the tablet sounds." My choices when asked: walk speed lowered to about 1.5 m/s so one step every 0.5 s (my footstep interval) is about 0.75 m; an alert walk; a run animation later (to be made separately). **Claude's part:** an in-place walk computed from the speed: each foot is on the ground for half the cycle and moves back at exactly 1.5 m/s (no sliding), then swings forward 10 cm high; the heel lifts up to 28° around the ball of the foot at the end of contact; hips 10 cm lower than standing with a 1.2 cm bob twice per cycle, 1.5 cm side sway, and a 6° forward lean. Every posed controller is keyed every 2 frames | Accepted for play-testing (2026-12-21); checked with Workbench render strips (front and side); in the game one foot moves 0.74 m front to back over a cycle (Blender: 0.73 m) and the planted foot moves back at 1.51 m/s while the body walks at 1.50 m/s | None yet | `AnimationTree` in `humanoid.tscn`: a new root blend tree `Locomotion` adds `walk` (through the blend space `gait` and time scale `gait_scale`) on the lower-body bones only (filter: `root.x` and the leg bones), over the tablet state machine, by horizontal speed; from 2026-12-21 (later) the blend space also has ANIM-RUN-01 at 6 m/s, and `walk` is no longer sped up for sprinting **2026-12-21 revision:** User feedback (translated): “The whole pelvis sinks down a notch when walking.” Codex rebuilt the walk in xz_anim7.blend: hip height 0.907–0.931 m, alternating arm swing and chest turn. The free right arm swings during one-hand tablet use. Reviewed both camera angles. The following xz_anim8 revision tightened the foot trajectory at heel contact and toe-off. Maximum walking knee angle 159.6 degrees. Replaced in game; awaiting user visual approval. **2026-12-21, shoulder and wrist revision:** The user asked for a more open shoulder stance, greater backward arm swing and palms facing slightly forward, for walking as well as running. Codex (GPT-6), Blender 5.2.2 LTS: keyed both shoulders, elbow guides and wrist IK in xz_anim11.blend. The user found the result unnatural; not visually accepted. The subsequently collected tutorials and CMU data are prospective references only. |
| ANIM-WALK-01 / ANIM-RUN-01 (xz_anim12.blend revision, 2026-12-21) | Codex (GPT-6), Blender 5.2.2 LTS, original rig keyframes at 30 fps | My direction (translated): “Use tutorials one and three. I will look at the result and tell you if I am dissatisfied.” I chose the two references. Codex studied the runner’s elbow and wrist in side view and shoulder-led walk posing, then keyed the original rig. [Running reference](https://www.youtube.com/watch?v=w_g1i6tzNGk) and [walk tutorial](https://www.youtube.com/watch?v=nRtT7Gr6S2o&t=1029s). | Superseded after the user requested a more natural walk and run. | main_character.glb, walk and run |
| ANIM-WALK-01 (xz_anim13.blend revision, 2026-12-21) | Codex (GPT-6), local Blender 5.2.2 LTS, frames 0–30 at 30 fps | User direction translated from Chinese: “Redo the walk and run. Make them more natural, more like a real person. The walk and run animations you made are really poor. I switched to Astra 6.3 [the voice input wrote "Oscar"; corrected by me on 2026-12-21] and hope you can do a little better, can you?” The user set speed and cadence. Codex keyed the existing rig. Rebuilt heel contact, weight transfer, toe roll and low foot recovery. Raised the lowest pelvis position after the first test. Prior study references are listed under xz_anim12. | Accepted by the user on 2026-12-21 after reviewing the delivered animation previews (my response in Chinese, translated: “That works now”). | main_character.glb, walk |
| ANIM-RUN-01 (xz_anim13.blend revision, 2026-12-21) | Codex (GPT-6), local Blender 5.2.2 LTS, frames 0–18 at 30 fps | User direction translated from Chinese: “Redo the walk and run. Make them more natural, more like a real person. The walk and run animations you made are really poor. I switched to Astra 6.3 [the voice input wrote "Oscar"; corrected by me on 2026-12-21] and hope you can do a little better, can you?” The user set speed and cadence. Codex keyed the existing rig. Rebuilt push-off, flight, heel recovery and opposing arm drive. Prior study references are listed under xz_anim12. | Accepted by the user on 2026-12-21 after reviewing the delivered animation previews (my response in Chinese, translated: “That works now”). | main_character.glb, run |
| ANIM-RUN-01 (action `run` in `xz_anim5.blend`, frames 0–18 at 30 fps = one 0.6-second loop, 2026-12-21) | Codex (GPT-6) with local Blender 5.2.2 LTS (recorded by Codex in a note beside the main-character Blender files, which are not uploaded (~35 MB each)) | My request to Codex (English translation of the Codex record): "Make a new looping run action `run` (in place, lower body plus pelvis bob)", one step every 0.3 s to match 6 m/s; I confirmed "yes, keep the walk's style", and that holding the tablet in one hand still only allows walking. **Codex's part:** an alert run made with the pelvis, both foot IK controllers and both knee-direction controllers; the feet are 9 frames apart; every frame keys position and rotation of the five controllers; ground contact calibrated to the lowest point of the deformed mesh; no external motion imported. Codex checked that the nine earlier source actions were unchanged | Accepted for play-testing (my statement, 2026-12-21: "the run is done too"). Claude's checks: Workbench render strips (front and side); in Blender the planted foot moves back 0.2 m per frame (6 m/s, no sliding); in the game one foot moves 1.009 m front to back over a cycle at 6 m/s | None yet | Exported from `xz_anim6.blend` (MAIN-CHAR-GLB-01); `AnimationTree` in `humanoid.tscn`: point `run` at 6 m/s in the blend space `gait`, played at 1× at running speed (`_gait_time_scale()` in `humanoid.gd`) **2026-12-21 revision:** The user returned the first run: “Both legs get squeezed into a fragment, a sheet of paper” and “the upper body does not move at all.” Codex rebuilt contact and recovery, knee pole targets, pelvis, torso and both arms in xz_anim7.blend. Local numerical posing, no external motion input or seed. In game the ground gait switches off on takeoff. User feedback on the side views: frames 6–8 and 15–17 appeared to bend backward. Codex saved xz_anim8.blend and shortened the reaching trajectory while adjusting ankle height. Across quarter-frame samples the straightest knee angle fell from 179.7 to 158.1 degrees. Godot now checks the knees on the blended mesh skeleton. Final Workbench strips and a six-frame detail are awaiting user visual approval. **2026-12-21, full-body revision:** The user returned the xz_anim8 run: “Refer to how a normal person runs, how their muscles move. The other parts of the body need to coordinate too.” Codex (GPT-6) authored xz_anim9.blend in local Blender 5.2.2 LTS. Source research and exact feedback are recorded in the adjacent Chinese notes. Added pelvis weight transfer and rotation, timed thoracic and shoulder response, neck compensation, elbow-driven arm arcs, aligned wrists and relaxed fingers. No external animation. Runtime verified; awaiting visual approval. **2026-12-21, arm timing:** The user asked, “When the left leg steps forward, shouldn’t the right arm swing forward, and the left arm when the right leg steps forward?” Codex (GPT-6), local Blender 5.2.2 LTS: moved arm swing and associated torso yaw 2.75 frames earlier in xz_anim10.blend. World-space markers distinguish anatomical sides in the preview. Both new stride-timing checks fail on the previous clip and pass on the replacement. Awaiting visual approval. **2026-12-21, shoulder and wrist revision:** The user asked for a more open shoulder stance, greater backward arm swing and palms facing slightly forward, for walking as well as running. Codex (GPT-6), Blender 5.2.2 LTS: keyed both shoulders, elbow guides and wrist IK in xz_anim11.blend. The user found the result unnatural; not visually accepted. The subsequently collected tutorials and CMU data are prospective references only. |
| ANIM-RUN-01 (run in xz_anim5.blend) | Codex (GPT-6), Blender 5.2.2 LTS, headless keyframing | My direction (translated): “Create a looping run in place, lower body plus pelvic bounce. One step every 0.3 seconds, two steps per cycle. Match 6 m/s.” I chose the alert gait and kept the one-hand tablet movement rule. Codex posed and keyed the five lower-body controllers at every frame from 0 to 18 at 30 fps. | Rejected after user review. Front and side Workbench frames 0–18 show a tightly folded recovery leg and a rigid upper body. Original actions checked against xz_anim4.blend. | No manual edits reported. | Intended for the sprint point in Gait; source only. |
| ENV-PARTSBOX-01 (parts crate placeholder, 2026-12-21) | Claude Code (Claude Opus 5.5), writing GDScript that builds Godot primitives at run time | Prompt (my words, 2026-12-21, typed in Chinese; English translation): "When we dismantle a piece of furniture, spawn a box in place that takes 2 × 2 cells … we first make a cube that holds the parts returned by the dismantling." Claude made it in `BaseMap.spawn_parts_box()`: a `Visual` MeshInstance3D with a BoxMesh 1 × 1 × 1 m (2 × 2 cells of 0.5 m) in a flat grey-brown StandardMaterial3D (albedo 0.45, 0.42, 0.38), a StaticBody3D with a BoxShape3D of the same size, and a take-only StorageBox | Accepted (my verdict, 2026-12-21: "OK, I think the crate is fine now" — the crate is fine and the name "Parts crate" stays); placeholder look kept | None | `godot/maps/base/base_map.gd` (`spawn_parts_box()`); appears where a piece of furniture was dismantled in the base |
| AVATAR-SPRITE-01 (Blender render of the main character, 2026-11-22) | Claude Code (Claude Opus 5.5) + Blender 5.2.2 via the Blender MCP; rendered with Workbench | Prompt (my words, typed in Chinese; English translation): "A, the taskbar avatar", then "Go with the proposal." I accepted Claude's proposal: a looping taskbar avatar of the main character standing idle and breathing, a chest-up bust turned slightly, 8 frames at 4 fps, 128 px frames shown at 56 px. In the working copy of the commissioned model (`xz_anim.blend`), Claude keyed a 64-frame cyclic action `avatar_idle_breathe` (at the peak, shoulders up 1.7 cm and head up 6 mm). It rendered every 8th frame from an orthographic camera (Workbench, studio light, texture colours, Standard view transform, transparent background, 128 × 128) and stitched the 8 frames 8 × 1 with Blender's image API | Superseded (my decision, 2026-11-22). The taskbar is too small for a bust, so I switched to a pixel-art avatar, head only and fully frontal (AVATAR-SPRITE-02) | None | Not used. Thumbnail: `design/rejected/avatar-sprite-01-blender-bust-thumb.png` |
| AVATAR-SPRITE-02 (`design/avatar-sprite/avatar-idle-front-sheet-4x2-56.png`, 2026-11-22) | OpenAI image generation (the image tool inside Codex, OpenAI); model version, seed and sampler not returned | My prompt to Codex: AV1 (avatar prompt appendix below; typed in Chinese, English translation). In it I pointed to `design/character/modelref-front-face.png` (my front modeling reference with facial features; in my working folder its file name starts with a Chinese label), `design/character/character-three-quarter.png`, the other design images in `design/character`, and `design/avatar/ref-blender-breathe-sheet.png` (AVATAR-SPRITE-01). The last one had already been moved during a folder cleanup; Codex reported it missing and did not use it. **Codex did not generate eight frames.** It wrote its own English prompt for the image tool (AV2, saved as `design/avatar-sprite/avatar-idle-front-generation-prompt.txt`) asking for ONE front-facing master head, transparent background, generated at 1254 × 1254 (this raw output was not saved). I uploaded the front reference in the Codex chat and gave the three-quarter view by path; I chose the Codex conversation I had used earlier to design the character, so it may also have drawn on that conversation. Every design reference comes from `design/character` (Codex's own log says the image tool received the uploaded front image plus `character-three-quarter.png`, and that it reviewed `modelref-front-face.png` to check the result). Codex then built the sheet locally in code: crop at alpha ≥ 128, nearest-neighbour downscale to 46 px on the longest side, quantise to a fixed 16-colour palette (15 used), make alpha 0/255 only, add a dark 1-px outline, fill one missing pixel of the X hair clip at (40, 29), and copy the head into 8 cells of 56 × 56 with vertical offsets 0, 0, 0, −1, −1, −1, −1, −1 (4 × 2 sheet, 224 × 112). It also wrote (all now in `design/avatar-sprite/`) `avatar-idle-front-master-56.png`, an 8× preview `avatar-idle-front-sheet-4x2-8x.png` and a check file `avatar-idle-front-verification.json` (alpha only 0/255, 15 colours, every frame identical after undoing the shift, frame 8 differs from frame 1). Claude re-checked the sheet pixel by pixel and found the same: only two distinct images | **Accepted after an edit** (my decision, 2026-11-22). I am happy with the style, but the motion had only two distinct images, so I asked for a blink that overlaps the head motion ("don't finish one motion before starting the next; start closing the eyes on the 2nd–3rd frame after the head starts to sink") | Codex's edits are listed in the previous column. Then Claude with Pillow, at my request: drew half-closed and closed eyes using only colours already in the image (rows 35–38, x 17–23 and 31–37 of the lower head position) and re-laid the frames out 8 × 1: frame 1 eyes open, head low; 2 half-closed, low; 3 closed, low; 4 half-open, head up 1 px; 5–8 open, up. Result: `design/avatar-sprite/avatar-idle-front-blink-8x1-56.png`, 448 × 56, still 15 colours. Codex's sheet is kept unchanged. Codex had also appended a Chinese draft of this log to the end of this file; Claude merged its content into this row and removed the draft | Used (2026-11-22, merged into my working project): the 8 × 1 blink sheet is copied to `godot/computer_system/tablet_os/system/pixel_head/avatar-idle-front-blink-8x1-56.png` (with an `ATTRIBUTION.md`) and shown at the left end of the tablet OS taskbar (`pixel_head.tscn`, 8 frames, a 2-second loop played by its own `AnimationPlayer`) |
| UI-ICON-THIS-PC-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI1 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254 | Cleaned up and delivered [to be confirmed]. A rugged tablet outline with three warm-yellow storage blocks; readable at 32 and 48 px on the bright blue desktop | Set up a 32 × 32 pixel grid locally, subject 26 × 21, quantised to 8 colours, background alpha set to 0, filled in the 10 transparent logical pixels inside the screen, then enlarged 8× with nearest-neighbour and exported as a 256 × 256 PNG | The "This PC" entry on the tablet desktop. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "This PC"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/this_pc/icons/this_pc_app.png` (pixels unchanged) |
| UI-ICON-FOLDER-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI2 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254 | Cleaned up and delivered [to be confirmed]. The raised tab at the upper left of an ordinary folder and the warm-yellow front make it recognisable; checked on the same screen as "This PC" | Aligned to a 32 × 32 grid, subject 26 × 21. Graphite black, cream white, ochre and warm amber taken from the existing "This PC" palette. Filled the transparent gap in the folder's front, restored the flat colour blocks, tidied the tab's pixel outline, enlarged 8× with nearest-neighbour to 256 × 256, alpha 0 or 255 | Folder icon. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Folder"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/this_pc/icons/this_pc_folder.png` (pixels unchanged) |
| UI-ICON-BASE-HDD-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI3 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1129 × 1393 | Cleaned up and delivered [to be confirmed]. The upright steel-grey casing, large round platter and diagonal read/write arm set it apart from the horizontal warm-yellow folder | Kept the generated image's aspect ratio, aligned to a 32 × 32 grid, subject 18 × 26. Quantised to 7 colours from the shared palette, background alpha set to 0, enlarged 8× with nearest-neighbour and exported as a 256 × 256 PNG. Checked the 32 and 48 px previews on a bright blue background | Storage-drive icon for the base computer. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Base computer hard disk"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/this_pc/icons/this_pc_drive_base_computer.png` (pixels unchanged) |
| UI-ICON-USB-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI4 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1272 × 1236 | Cleaned up and delivered [to be confirmed]. The short horizontal graphite casing and the silver-grey plug with two slots set it apart from the platter outline of the upright hard disk | Kept the generated image's proportions, aligned to a 32 × 32 grid, subject 26 × 10. Quantised to 7 colours from the shared palette, cleaned up the background transparency, enlarged 8× with nearest-neighbour to 256 × 256. Checked the 32 and 48 px display on a bright blue background side by side with the hard disk | USB drive icon. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "USB drive"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/this_pc/icons/this_pc_drive_usb.png` (pixels unchanged) |
| UI-ICON-GENERIC-FILE-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI5 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254 | Cleaned up and delivered [to be confirmed]. A single blank sheet with its upper-right corner folded stands for an unknown file type; the paper is kept as an unmarked warm-white area | Kept the generated image's proportions, aligned to a 32 × 32 grid, subject 19 × 26, quantised to 4 colours of the shared palette, enlarged 8× with nearest-neighbour to a transparent 256 × 256 PNG. Checked the 32 and 48 px display on a bright blue background | Generic file icon. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Generic file"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/this_pc/icons/this_pc_file_unknown.png` (pixels unchanged) |
| UI-ICON-TRASH-EMPTY-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI6 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254 | Cleaned up and delivered [to be confirmed]. The metal bin's mouth, seen slightly from above, and the empty dark inner wall show the empty state | Aligned to a 32 × 32 pixel grid, subject 24 × 26, 6 colours of the shared palette. Patched an unintended transparent area and gradient on the front of the bin, tidied the graphite outline and the upper-left highlight on the rim, then enlarged 8× with nearest-neighbour and exported a transparent PNG | The tablet OS's empty trash icon. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Trash (empty)"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/tablet_os/system/desktop/icons/desktop_trash_empty.png` (pixels unchanged) |
| UI-ICON-TRASH-FULL-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI7 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation of a layer with two crumpled paper wads, raw output 1893 × 831 | Delivered after compositing the paper-wad layer [to be confirmed]. The base is the finished empty-state icon; the paper wads show that there is something in the bin | Quantised the paper-wad layer to 3 colours of the shared palette and shrank it to 14 × 6 logical pixels. Composited it within the dark inner wall of the empty bin, with the rim covering 1 logical pixel of a paper wad. 52 logical pixels inside the bin mouth changed in total; verified that the alpha and every pixel outside the bin mouth are identical in the two PNGs; checked the 32 and 48 px previews | The tablet OS's non-empty trash icon. Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Trash (with something in it)"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/tablet_os/system/desktop/icons/desktop_trash_full.png` (pixels unchanged) |
| UI-ICON-MEMO-FILE-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI8 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1507 × 1044, a layer of marks for the paper | Cleaned up and delivered [to be confirmed]. Keeps the generic-file base image; three horizontal lines and one red hand-drawn line show a file you can type in and draw on. | Shrank the marks layer to 13 × 9 logical pixels, quantised it to dark grey and brick red, and added 3 logical pixels to join up the red line. Only 41 logical pixels of the paper changed; the result has 6 colours. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Memo file"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/mome_doc_write_allowed.png` (pixels unchanged) |
| UI-ICON-MEMO-READONLY-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI9 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1261 × 1247, a small-lock layer | Cleaned up and delivered [to be confirmed]. Shares the ordinary memo base image and only adds a small lock at the lower right. | Sampled the lock layer at 7 × 7 logical pixels, keeping the hollow inside the shackle and the 1-pixel edge line; only 34 logical pixels at the lower right changed; the result has 7 colours. The transparent outline is the same as the ordinary version's. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Read-only memo file"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/mome_doc_read_only.png` (pixels unchanged) |
| UI-ICON-MEMO-APP-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI10 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254, a notepad and a red pen | Cleaned up and delivered [to be confirmed]. The binding loops, the thick back cover and the diagonal red pen set the app apart from a single file sheet. | Aligned to a 32 × 32 pixel grid, subject 25 × 26, quantised to 11 colours of the shared palette, enlarged 8× with nearest-neighbour. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Memo app"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/thought_pad_app.png` (pixels unchanged) |
| UI-ICON-MEMO-PEN-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI11 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254, a single red pen | Cleaned up and delivered [to be confirmed]. Reuses the colours of the red pen in the app icon; the long diagonal barrel and the dark nib show the pen tool. | Aligned to a 32 × 32 pixel grid, subject 23 × 26, quantised to 6 colours of the shared palette, enlarged 8× with nearest-neighbour. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Red pen"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/thought_pad_pen.png` (pixels unchanged) |
| UI-ICON-MEMO-ERASER-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI12 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254, a single eraser | Cleaned up and delivered [to be confirmed]. A short, wide, diagonal block of red rubber with a warm-white paper sleeve; its outline is distinct from the red pen's. | Aligned to a 32 × 32 pixel grid, subject 26 × 14, restored 20 outline logical pixels to graphite, result 6 colours, enlarged 8× with nearest-neighbour. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Eraser"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/thought_pad_eraser.png` (pixels unchanged) |
| UI-ICON-UNDO-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI13 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254, a turning-back arrow | Cleaned up and delivered [to be confirmed]. A curved arrow pointing left, meaning "undo the last step". | Aligned to a 32 × 32 pixel grid, subject 26 × 21, 5 colours of the shared palette, enlarged 8× with nearest-neighbour. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Undo"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/thought_pad_undo.png` (pixels unchanged) |
| UI-ICON-NEW-FILE-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI14 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1536 × 1024, a plus-sign layer | Cleaned up and delivered [to be confirmed]. A small plus sign added at the lower right of the generic file's blank paper, meaning "new file". | Shrank the plus sign to 7 × 7 logical pixels, quantised to graphite and amber. Used the finished 5th icon (UI5) as the base and changed only 33 logical pixels at the lower right of the paper. The result has 5 colours in total. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "New"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/thought_pad_new.png` (pixels unchanged) |
| UI-ICON-SAVE-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI15 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254, an arrow and a tray | Cleaned up and delivered [to be confirmed]. A down arrow aimed at an open tray, meaning "save". | Aligned to a 32 × 32 pixel grid, subject 24 × 26, restored one row of 22 logical pixels on the tray's inner edge to ochre, result 6 colours, enlarged 8× with nearest-neighbour. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Save"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/apps/thought_pad/icons/thought_pad_save.png` (pixels unchanged) |
| UI-ICON-WARNING-01 (2026-11-25) | OpenAI built-in image generation tool (Codex); version, seed and sampler not returned | See the original prompt UI16 at the end of this file; the exclusions are written into the prompt. Transparent background on, one generation, raw output 1254 × 1254, an amber triangular sign | Cleaned up and delivered [to be confirmed]. Inside the amber triangle, a separate vertical block and a square dot form the warning mark. | Aligned to a 32 × 32 pixel grid, subject 26 × 24, restored 8 edge logical pixels to graphite, result 6 colours, enlarged 8× with nearest-neighbour. The result is a 256 × 256 transparent PNG; the 32 and 48 px previews on a bright blue background were checked. | Delivered to my local asset library outside this repo (small-icon folder, Chinese file name meaning "Warning"); on 2026-11-28 copied as it is, renamed and wired into Godot: `godot/computer_system/tablet_os/system/icons/tablet_os_warning.png`, `godot/computer_system/ui/file_menu/icons/file_menu_warning.png` (pixels unchanged) |

**About the SFX rows:** the prompts, seeds, and settings were read back from the workflow that ComfyUI embeds in each output FLAC/MP3, so they are exact. Each run used batch size 2 and saved two files, which share one seed. Many runs inside one row are rerolls: I kept the prompt and changed the seed, or changed the length setting slightly, to get new variations. Because the prompt states the sound's duration, the extra length is silence at the end of the file. The full prompt texts are in the audio appendix at the end of this file. I listened to every output; the rejected audio stays in my local ComfyUI output folder and is not uploaded (audio has no thumbnail).
**Reproducibility check:** when I heard a result I was satisfied with, I ran the same prompt and seed again to check that the model gives the same output. The decoded audio is identical in these re-runs (checked by Claude with an MD5 of the decoded audio; the file bytes differ only in the embedded metadata): `00002`/`00004`, `00003`/`00005`, `00064`/`00066`, `00065`/`00067`, `00084`/`00086`, `00085`/`00087`, `00106`/`00108`, `00107`/`00109`, `00144`/`00146`, `00145`/`00147`, `00156`/`00160`, `00157`/`00161`.
**Negative prompts had no effect (found by Claude afterwards):** outputs that differ only in the negative prompt came out identical: `00102` (A16, negative A14) = `00104` (A17, empty negative), and `00138` = `00140` = `00142` (A25, A26, A27: "not too many noise" / "too many noise" / "too much noise"). Every audio run used CFG 1.0, and at CFG 1.0 ComfyUI's sampler does not use the negative prompt, so none of the audio negative prompts in this log changed the output. Only the positive prompt, seed, and length did.

### Prompt appendix (ComfyUI)

**P1** (CHAR-REF-00)
```text
masterpiece, best quality, newest, high resolution, aesthetic, excellent, year 2026,
1girl, solo, full body, standing, neutral pose, front view, looking at viewer,
anime character design, tactical female character, modern tactical outfit,
black tactical vest, plate carrier, utility pouches, combat belt, fitted combat uniform,
layered clothing, gloves, knee pads, boots,
clean silhouette, clear clothing construction, functional gear,
plain light background, studio lighting, character concept art, game character design
```

**N1**
```text
nsfw, worst quality, old, early, low quality, lowres, signature, username, logo,
bad hands, mutated hands, extra fingers, missing fingers,
blurry, text, watermark, cropped, multiple people, background clutter
```

**P2** (CHAR-REF-02, `00011`)
```text
anime character design sheet, character turnaround, same girl, consistent appearance, full body, clean presentation, concept art, game character design, production reference sheet, plain light gray background, flat studio lighting, clear silhouette, practical design, matte materials, realistic fabric rendering, non-glossy surfaces, non-reflective clothing, subdued dark color palette, dark navy, charcoal black, cool gray accents

young anime female, calm and composed expression, feminine but short hairstyle, dark navy blue short bob haircut, chin-length bob, straight blunt bangs, hime cut, soft side locks framing the face, blue-gray eyes

school tactical outfit, dark pleated skirt, matte black opaque tights, 80D+ opaque tights, thick matte black tights, long sleeve school-style top, school uniform inspired inner layer, dark outer jacket or dark school outerwear, lightweight but thick plate carrier, compact but thick ballistic vest, substantial chest rig thickness, front magazine pouches on the chest, additional small side pouches on the vest, side utility pouches, side medical pouch, tactical belt, large rear-left utility pouch on the belt, dedicated tactical tablet pouch integrated into the large rear-left pouch area, right-side pistol magazine pouches on the belt, right thigh holster, black tactical ankle boots, practical tactical equipment, tactical straps and buckles, believable load-bearing gear, functional outfit
front view, side view, back view, three full-body views of the same character, character turnaround sheet, front side back layout, aligned standing poses, neutral standing pose, arms relaxed naturally, easy-to-read design sheet layout
```

**N2**
```text
glossy fabric, shiny fabric, reflective clothing, wet look, latex, pvc, leather leggings, leather pants, rubber, plastic-like material, metallic cloth, skintight clothing, bodysuit, catsuit, yoga pants, leggings, overly glossy tights, transparent tights, skin-tight pants, fetishwear, exaggerated shine, cheap AI look, overdesigned details, random accessories, inconsistent outfit, inconsistent face, inconsistent hair, extra pouches in random places, broken gear layout, unrealistic materials, bad anatomy, extra fingers, missing fingers, malformed hands, distorted legs, deformed skirt, bad boots, text, watermark, logo, cropped body, multiple different characters, messy background, dramatic cinematic lighting, strong rim light, overexposed highlights
```

**P3** (CHAR-REF-02, `00012`–`00014`)
```text
anime character design sheet, character turnaround, production reference sheet, concept art, 2D illustration, polished anime concept illustration, clean lineart, soft cel shading, matte rendering, muted dark palette, subdued colors, dark navy, charcoal black, cool gray accents, plain light gray background, flat studio lighting, clear silhouette, readable outfit design, orthographic presentation, outfit breakdown, design clarity, elegant layout, full body character sheet

same girl, consistent appearance, calm and composed expression, blue-gray eyes, feminine short hairstyle, dark navy blue short bob haircut, chin-length bob, straight blunt bangs, hime cut, soft side locks framing the face

school tactical outfit, dark pleated skirt, matte black opaque tights, 80D+ opaque tights, thick matte black tights, school-inspired long sleeve top, dark outerwear, compact but thick plate carrier, substantial ballistic vest thickness, front magazine pouches, additional side utility pouches, side medical pouch, tactical belt, large rear-left utility pouch, dedicated tactical tablet pouch, right-side pistol magazine pouches, right thigh holster, black tactical ankle boots, practical tactical equipment, believable load-bearing gear, functional outfit, dark school tactical aesthetic
front view, side view, back view, three full-body views of the same character, front side back layout, aligned standing poses, neutral standing pose, arms relaxed naturally, easy-to-read design sheet layout, character turnaround sheet
```

**N3**
```text
photorealistic, realistic, hyperrealistic, 3d render, cgi, game render, unreal engine, octane render, plastic skin, rubbery skin, mannequin, doll-like face, waxy shading, glossy fabric, shiny fabric, reflective tights, wet look, latex, pvc, leather leggings, overly glossy tights, transparent tights, skin-tight bodysuit, catsuit, fetishwear, overly rendered skin, strong specular highlights, harsh rim light, cinematic bloom, overly dramatic lighting, excessive realism, random extra accessories, broken gear layout, bad anatomy, extra fingers, missing fingers, distorted hands, malformed legs, deformed skirt, text, watermark, logo, messy background
```

### Audio prompt appendix (Stable Audio 3 Small SFX, ComfyUI)
A3 has the same positive prompt as A2. A19–A21 contain a negative prompt I typed in Chinese; it is given below in English translation.

**A1** — positive
```text
short tactical electronic device power-on sound effect,
rugged military handheld computer booting up,
two brief digital confirmation beeps followed by a rising electronic activation tone,
dry narrow-band synthesized sound,
subtle low-frequency electrical pulse,
slightly gritty retro-digital texture,
compact utilitarian interface sound,
precise and restrained,
late 20th century military electronics aesthetic,
duration about 1 second,
single isolated sound effect
```
Negative
```text
music, song, melody, rhythm, beat, drums, bassline,
ambient music, background music,
cinematic soundtrack, trailer sound,
orchestral, musical chord,
long drone, sustained tone,
huge sci-fi whoosh, laser gun,
magic sound, fantasy sound,
smartphone notification,
cute UI sound, arcade sound,
reverb, echo, ambience,
speech, voice, vocals,
multiple repeated sounds,
long sound effect
```

**A2** — positive
```text
short military handheld terminal power-on sound effect,
compact electronic startup sequence,
soft low electronic pulse followed by two quiet digital initialization tones,
gentle rising system activation sound,
warm mid-frequency electronic body,
subtle low-frequency hum,
restrained retro-digital texture,
small rugged computer speaker,
controlled and functional,
soft attack,
smooth transient,
short decay,
no sudden impact,
no harsh high frequencies,
single isolated sound effect,
duration about 1 second
```
Negative
```text
harsh, sharp, piercing, screeching, shrill,
high-pitched alarm, loud beep,
explosive transient, impact sound,
electrical spark, glitch burst,
distortion burst, clipping,
laser, weapon sound,
siren, warning alarm,
cinematic boom, trailer sound,
music, melody, rhythm, beat,
reverb, echo,
voice, speech, vocals
```

**A3** — positive
```text
short military handheld terminal power-on sound effect,
compact electronic startup sequence,
soft low electronic pulse followed by two quiet digital initialization tones,
gentle rising system activation sound,
warm mid-frequency electronic body,
subtle low-frequency hum,
restrained retro-digital texture,
small rugged computer speaker,
controlled and functional,
soft attack,
smooth transient,
short decay,
no sudden impact,
no harsh high frequencies,
single isolated sound effect,
duration about 1 second
```
Negative: (empty)

**A4** — positive
```text
short rugged military handheld terminal power-on sound effect,
one clear electronic confirmation beep,
distinct single mid-pitched beep around 900 Hz,
the beep is layered with a brief filtered radio static burst,
subtle radio squelch,
short RF interference texture,
tiny digital chatter and electrical noise,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,
dry and compact,
utilitarian late-20th-century military electronics,
brief electronic startup tail after the beep,
controlled and restrained,
single isolated sound effect,
duration about 1 second
```
Negative
```text
piercing beep, shrill tone, very high pitch,
screech, harsh alarm, siren,
explosive transient, impact,
laser, sci-fi weapon,
clean smartphone notification,
cute UI sound, arcade sound,
pure sine wave,
smooth pristine digital tone,
music, melody, chord, rhythm, beat,
cinematic boom, cinematic whoosh,
long drone, long sustained tone,
heavy distortion, clipping,
reverb, echo,
voice, speech, vocals
```

**A5** — positive
```text
short rugged military handheld terminal power-off sound effect,
one clear electronic confirmation beep,
distinct single mid-pitched beep around 850 Hz,
the beep has a subtle downward pitch movement,
layered with a brief filtered military radio static burst,
short radio squelch,
subtle RF interference texture,
tiny digital chatter and electrical noise,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

after the beep, a short descending electronic shutdown tone,
the sound loses energy and falls downward,
brief power-disconnect sensation,
tiny relay-like cutoff click near the end,
short crackling digital noise tail fading into silence,

dry and compact,
utilitarian late-20th-century military electronics,
controlled and restrained,
single isolated sound effect,
duration about 1 second
```
Negative
```text
piercing beep, shrill tone, very high pitch,
screech, harsh alarm, siren,
rising startup tone,
positive confirmation chime,
explosive transient, impact,
laser, sci-fi weapon,
clean smartphone notification,
cute UI sound, arcade sound,
pure sine wave,
smooth pristine digital tone,
music, melody, chord, rhythm, beat,
cinematic boom, cinematic whoosh,
long drone, long sustained tone,
heavy distortion, clipping,
large reverb, echo,
voice, speech, vocals
```

**A6** — positive
```text
ultra-short rugged military handheld terminal cursor sound effect,
one clear compact electronic navigation beep,
distinct single mid-high pitched beep around 1 kHz,
very short duration,
fast attack and fast decay,

the beep is layered with a tiny filtered radio static burst,
brief radio squelch texture,
subtle RF interference,
tiny digital chatter,
gritty communications equipment noise,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

precise and functional,
dry and compact,
restrained late-20th-century military electronics aesthetic,
single isolated interface sound,
no sustained tail,
duration about 0.1 second
```
Negative
```text
long beep, sustained tone,
multiple beeps, repeated beeps,
piercing, shrill, screeching,
alarm, siren, warning buzzer,
large startup sound, shutdown sound,
explosive transient,
laser, sci-fi weapon,
smartphone notification,
cute UI sound,
arcade sound,
coin sound,
keyboard click,
mouse click,
music, melody, rhythm, beat,
cinematic sound,
reverb, echo,
voice, speech, vocals
```

**A7** — positive
```text
ultra-short rugged military handheld terminal cursor sound effect,
one compact low-mid electronic navigation tone,
a rounded short "doo" style confirmation sound,
main tone centered around 500 to 600 Hz,
soft attack and short decay,
warm low-mid electronic body,
subtle low-frequency weight,

the tone is layered with a tiny filtered radio static burst,
brief dark radio squelch texture,
subtle RF interference,
very small amount of digital chatter,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

dark, restrained, compact and functional,
not bright,
not sharp,
single isolated interface sound,
duration about 0.12 seconds
```
Negative
```text
high-pitched beep,
bright beep,
sharp chirp,
piercing tone,
shrill sound,
thin electronic tone,
1 kHz beep,
high frequency,
strong upper harmonics,
screech,
alarm,
siren,
warning buzzer,
multiple beeps,
repeated beeps,
long sustained tone,
smartphone notification,
cute UI sound,
arcade sound,
laser,
music,
melody,
rhythm,
reverb,
echo,
voice,
speech,
vocals
```

**A8** — positive
```text
ultra-short rugged military handheld terminal cursor sound effect,
one compact low-mid electronic navigation tone,
a rounded short "doo" style confirmation sound,
main tone centered around 300 to 400 Hz,
soft attack and short decay,
warm low-mid electronic body,
subtle low-frequency weight,

the tone is layered with a tiny filtered radio static burst,
brief dark radio squelch texture,
subtle RF interference,
very small amount of digital chatter,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

dark, restrained, compact and functional,
not bright,
not sharp,
single isolated interface sound,
duration about 0.12 seconds
```
Negative: same as A7

**A9** — positive
```text
ultra-short rugged military handheld terminal cursor sound effect,
one compact low-mid electronic navigation tone,
a rounded short "doo" style confirmation sound,
main tone centered around 100 to 200 Hz,
soft attack and short decay,
warm low-mid electronic body,
subtle low-frequency weight,

the tone is layered with a tiny filtered radio static burst,
brief dark radio squelch texture,
subtle RF interference,
very small amount of digital chatter,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

dark, restrained, compact and functional,
not bright,
not sharp,
single isolated interface sound,
duration about 0.12 seconds
```
Negative: same as A7

**A10** — positive
```text
ultra-short rugged military handheld terminal cursor sound effect,
one compact low-mid electronic navigation tone,
a rounded short "doo" style confirmation sound,
main tone centered around 700 to 800 Hz,
soft attack and short decay,
warm low-mid electronic body,
subtle low-frequency weight,

the tone is layered with a tiny filtered radio static burst,
brief dark radio squelch texture,
subtle RF interference,
very small amount of digital chatter,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

dark, restrained, compact and functional,
not bright,
not sharp,
single isolated interface sound,
duration about 0.12 seconds
```
Negative: same as A7

**A11** — positive
```text
short rugged military handheld terminal error buzzer,
single low-mid electronic rejection tone,
dark compact buzzer centered around 400 to 500 Hz,
slightly descending pitch,
rough rounded electronic waveform,
subtle odd harmonics,
brief electromechanical buzzer texture,
controlled amplitude flutter,

layered with a short filtered military radio static burst,
dark radio squelch,
subtle RF interference,
tiny digital chatter,
gritty communications equipment noise,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

clear invalid-operation feedback,
firm and unpleasant but not piercing,
dry, compact and utilitarian,
restrained late-20th-century military electronics aesthetic,
single isolated sound effect,
duration about 0.3 seconds
```
Negative
```text
high-pitched buzzer,
sharp beep,
bright tone,
piercing alarm,
shrill sound,
screech,
siren,
emergency alarm,
multiple beeps,
repeating warning,
smartphone notification,
cute UI sound,
arcade sound,
laser,
cinematic warning,
explosion,
huge impact,
pure sine wave,
smooth clean digital tone,
music,
melody,
rhythm,
beat,
long sustained tone,
heavy distortion,
clipping,
large reverb,
echo,
voice,
speech,
vocals
```

**A12** — positive
```text
short rugged military handheld terminal error sound,
ONE single continuous low-mid electronic rejection tone,
only one sound event,
steady unmodulated tone,
no pulsing,
no repetition,
no tremolo,
no flutter,

dark compact buzzer centered around 400 to 500 Hz,
slightly descending pitch,
rounded rough electronic waveform,
subtle odd harmonics,
firm and controlled,

layered with a very subtle filtered military radio static texture,
dark radio squelch texture,
subtle RF interference,
gritty communications equipment character,
small military field radio speaker,
slightly lo-fi narrow-band electronics,

clear invalid-operation feedback,
dry, compact and utilitarian,
single isolated sound effect,
duration about 0.25 seconds
```
Negative
```text
multiple beeps,
repeated beeps,
repeating buzzer,
pulsing tone,
tremolo,
flutter,
vibrato,
stuttering,
rapid pulses,
oscillating volume,
alternating tones,
two-tone alarm,
warbling,
siren,

high-pitched buzzer,
sharp beep,
bright tone,
piercing alarm,
shrill sound,
screech,
smartphone notification,
arcade sound,
music,
melody,
rhythm,
beat,
long sustained tone,
heavy distortion,
reverb,
echo,
voice,
speech,
vocals
```

**A13** — positive
```text
short rugged military terminal error sound effect,

ONE single attention-getting electronic error tone,
exactly one tone event,
single steady tone around 1100 to 1300 Hz,
bright and sharp,
clear high-mid frequency warning tone,
short and immediate,
stable pitch from beginning to end,
constant tone character,
clean fast attack,
short clean decay,

no pitch movement,
no modulation,
no pulsing,

a tiny burst of filtered military radio static immediately before the tone,
a very short radio noise tail immediately after the tone,
the radio texture must NOT overlap heavily with the main tone,

small rugged communications device speaker,
slightly lo-fi narrow-band military electronics,
dry and compact,
utilitarian tactical equipment,
clear invalid-operation feedback,
single isolated sound effect,
duration about 0.2 seconds
```
Negative
```text
tremolo,
vibrato,
flutter,
warble,
wobble,
pulsing,
amplitude modulation,
frequency modulation,
pitch modulation,
pitch sweep,
descending pitch,
rising pitch,
detuned layers,
beating frequencies,

multiple beeps,
repeated beeps,
double beep,
triple beep,
stuttering,
rapid pulses,
repeating alarm,
oscillating tone,
two-tone alarm,
siren,

low pitched tone,
deep buzzer,
bass tone,
soft confirmation sound,

music,
melody,
rhythm,
beat,
arcade sound,
smartphone notification,
cinematic impact,
reverb,
echo,
voice,
speech,
vocals
```

**A14** — positive
```text
short rugged military handheld terminal error sound effect,

ONE single clear electronic error beep,
exactly one short tone event,
bright high-mid frequency beep,
main tone around 1500 to 1800 Hz,
clean sharp "di" style electronic tone,
short fast attack,
short clean decay,
stable pitch,
no pitch movement,
no modulation,
no pulsing,
no repetition,

a tiny filtered military radio static burst immediately before the beep,
very subtle short radio noise tail after the beep,
gritty communications equipment texture,
small military field radio speaker character,
slightly lo-fi narrow-band electronics,

attention-getting but controlled,
clear invalid-operation feedback,
dry and compact,
single isolated sound effect,
duration about 0.12 seconds
```
Negative
```text
low pitched tone,
deep tone,
deep buzzer,
rounded "doo" sound,
bass-heavy sound,

tremolo,
vibrato,
flutter,
warble,
wobble,
pulsing,
amplitude modulation,
frequency modulation,
pitch sweep,
detuned layers,
beating frequencies,

multiple beeps,
repeated beeps,
double beep,
triple beep,
stuttering,
repeating alarm,
two-tone alarm,
siren,

extremely piercing screech,
harsh clipping,
laser,
arcade sound,
smartphone melody,
music,
melody,
rhythm,
beat,
reverb,
echo,
voice,
speech,
vocals
```

**A15** — positive
```text
short rugged military handheld terminal error sound effect,

ONE single clear electronic error beep,
exactly one short tone event,
bright high-mid frequency beep,
main tone around 1500 to 1800 Hz,
clean sharp "di" style electronic tone,
short fast attack,
short clean decay,
stable pitch,
no pitch movement,
no modulation,
no pulsing,
no repetition,


attention-getting but controlled,
clear invalid-operation feedback,
dry and compact,
single isolated sound effect,
duration about 0.12 seconds
```
Negative: same as A14

**A16** — positive
```text
short rugged military handheld terminal error sound effect,



attention-getting but controlled,
clear invalid-operation feedback,
dry and compact,
single isolated sound effect,
duration about 0.12 seconds
```
Negative: same as A14

**A17** — positive
```text
short rugged military handheld terminal error sound effect,



attention-getting but controlled,
clear invalid-operation feedback,
dry and compact,
single isolated sound effect,
duration about 0.12 seconds
```
Negative: (empty)

**A18** — positive
```text
short rugged military handheld terminal error sound effect,

duration about 0.12 seconds
```
Negative: (empty)

**A19** — positive
```text
short rugged military handheld terminal error sound effect,

duration about 0.12 seconds
```
Negative
```text
[typed in Chinese; English translation] no multiple sounds, generate only one sound
```

**A20** — positive
```text
short rugged military handheld terminal error sound effect,
[typed in Chinese; English translation] no multiple sounds, generate only one sound
duration about 0.12 seconds
```
Negative: same as A19

**A21** — positive
```text
short rugged military handheld terminal error sound effect,
```
Negative: same as A19

**A22** — positive
```text
short rugged military handheld terminal error sound effect,
only one "doo" sound
```
Negative
```text
only one "doo"
```

**A23** — positive
```text
short rugged military handheld terminal error sound effect,
only one "dii" sound
sound should be shape
```
Negative: (empty)

**A24** — positive
```text
short rugged military handheld terminal error sound effect,
only one "di" sound
sound should be shape
```
Negative: (empty)

**A25** — positive
```text
short rugged military handheld terminal error sound effect,
only one "di" sound
sound should be shape
```
Negative
```text
not too many noise
```

**A26** — positive
```text
short rugged military handheld terminal error sound effect,
only one "di" sound
sound should be shape
```
Negative
```text
too many noise
```

**A27** — positive
```text
short rugged military handheld terminal error sound effect,
only one "di" sound
sound should be shape
```
Negative
```text
too much noise
```

**A28** — positive
```text
short military handheld terminal error sound effect,
only one "di" sound
sound should be shape
```
Negative: same as A27

**A29** — positive
```text
short military handheld terminal error sound effect,
only one "di" sound
sound should be sharp
```
Negative: same as A27

**A30** — positive
```text
short military handheld terminal error sound effect,tones go high to low
only one "di" sound
sound should be sharp
```
Negative: same as A27

**A31** — positive
```text
short military handheld terminal error sound effect,frequency go high to low
only one "di" sound
sound should be sharp
```
Negative: same as A27

### Avatar prompt appendix (2026-11-22)

**AV1** (my prompt to Codex for AVATAR-SPRITE-02; typed in Chinese, English translation):

```
<working-folder>/design/character/modelref-front-face.png (front modeling reference; Chinese file-name prefix omitted)
design/character/character-three-quarter.png: the character's appearance, so the hair, clothes, colours and design stay consistent.
<working-folder>\design\avatar\ref-blender-breathe-sheet.png
design/avatar/ref-blender-breathe-sheet.png: the 8-frame breathing sheet I just rendered in Blender, copied here, to set the framing, angle and size of the motion.
and the design images in <working-folder>\design\character. Make a pixel sprite animation sheet; the detailed requirements are below. I need a front-facing pixel image.

Using the front view of the character I uploaded, draw a set of pixel-art head animation frames for a small avatar in the game's UI taskbar.

[Character] (follow the reference; do not change the design)
- Anime schoolgirl agent, short deep navy blue bob, straight bangs, cheek-framing side locks, an X-shaped hair clip in the hair (on the right of the picture, the character's own left).
- Cool blue-grey eyes, calm expression.
- Reference colours: hair #1B2232, eyes #7E93AA.
- No badges, text, logos or background objects.

[Framing]
- Head only; no shoulders or body.
- Fully frontal: the face looks straight at the viewer, left-right symmetric, eyes looking straight ahead.
- The head is centred in its cell, with a little space above and on both sides.

[Animation]
- 8 frames in total, a "quiet idle" loop: the head moves gently up and down with the breath.
  Frame 1: lowest
  Frames 2-4: slowly rising
  Frame 5: highest, 1 pixel higher than frame 1
  Frames 6-8: slowly falling, close to frame 1
  After frame 8 it must loop straight back to frame 1, so frame 8 must not be exactly the same as frame 1.
- The 8 frames differ only by the 1-pixel height. The face, hair, hair clip, expression and size must be exactly the same in every frame: no sideways movement, no scaling, no blinking, no change of expression.

[Layout]
- The 8 frames are arranged in 4 columns x 2 rows (frames 1-4 on the first row, 5-8 on the second, left to right).
- Each frame sits in a square cell of exactly the same size, with the head in the same place in each cell. No borders, numbers or text between the cells.

[Pixel style]
- Real pixel art: each frame is a 56 x 56 pixel image shown enlarged, with uniform pixel size, hard edges, no anti-aliasing, no blur, no soft gradients.
- A limited palette (about 16 colours), with a 1-pixel dark outline so it reads on a dark background.

[Background]
- A PNG with a transparent background.
- If transparency is not possible, use a flat pure magenta #FF00FF background (not used anywhere on the character); do not draw a transparency checkerboard.
Download the original file to <working-folder>\design\character\sprite animation
```

**AV2** (the prompt Codex wrote for its image tool, in English, for the single master head; also saved as `design/avatar-sprite/avatar-idle-front-generation-prompt.txt`):

```
Use case: stylized-concept pixel sprite. Create ONE master front-facing HEAD ONLY pixel portrait of the exact female character in the reference images, to be used as the identical master for an eight-frame breathing UI avatar. Image 1 is the authoritative FRONT face and character design; image 2 is additional identity reference ONLY, do not use its three-quarter camera. Show a strict straight-on orthographic front head, both eyes looking straight forward, calm neutral expression, bilaterally symmetric facial features. Head only: end at the chin and hair ends, no neck extension, shoulders, collar, torso or clothing. Preserve short deep navy blue bob, straight bangs and cheek-framing side locks, cool blue-gray eyes; exactly one clearly readable X hair clip on SCREEN RIGHT, the character's left. Hair base #1B2232, eye base #7E93AA. Draw as authentic low-resolution 56 by 56 pixel sprite artwork, presented enlarged by an integer scale with perfectly square equally sized pixels, hard edges, no antialiasing, no gradients, no smooth painting, no blur. Approximately 16 flat colors total. A one-native-pixel dark outline, with restrained lighter outer hair edge pixels so it remains legible against dark UI backgrounds; no glow. Head centered in a SQUARE transparent canvas, with about 5 native pixels of margin at top, sides and bottom, fitting entire hair and chin. Keep reference's head proportions and serene eyes rather than oversized chibi eyes. Transparent alpha background, not a drawn checkerboard. No labels, lettering, numbers, badges, logos, objects, scene, decorative frame, grid or watermark. Output ONE single square master sprite, not a sprite sheet: the repeated 8-frame 4-column 2-row sheet will be assembled by copying this identical sprite with exact 1-pixel vertical shifts afterwards.
```

### Tablet OS icon prompts (2026-11-25)

#### UI1 (UI-ICON-THIS-PC-01)

```text
Use case: ui-mockup. Create exactly one original pixel-art desktop system icon for a fictional rugged tablet OS. Subject: the local device and all of its storage, represented by one compact rugged handheld tablet, seen straight from the front, with a wide inset screen, a thick protective casing with gently clipped, stepped corners, and two or three chunky horizontal storage blocks grouped inside the screen. Keep the silhouette of a tablet instantly readable. The storage blocks are screen content, not separate floating objects. Art direction: hand-placed pixels in the tradition of late-1990s and early-2000s desktop iconography; original silhouette and styling. Design on an effective 32 by 32 pixel grid, enlarged by integer nearest neighbor, with no antialiasing, blur, dithering or gradients. One logical pixel thick dark ink contour, consistent stepped 2-pixel corner cuts, restrained solid clusters of highlight and shade, single light from upper left. Limited high-contrast palette: deep graphite ink #20232A, warm steel-gray casing #77766E, warm off-white highlight #F5E8C9, muted olive-gray midtone #B4B19D, dark slate screen #303941, muted warm amber #E8B758 for simple storage blocks. It must stay clear at 32 and 48 pixels over bright desktop blue #0A71FF. Center the tablet in a square canvas with roughly 10 percent transparent breathing room; keep the silhouette compact and nearly square but a little wider than tall. The transparent background is actual alpha transparency, not a checkerboard. No cast shadow, glow, scene, tile, enclosing frame outside the real device, text, letters, numerals, logos, brands, watermark, extraneous elements, fine marks, drop shadows or presentation mockup. Output one isolated square icon.
```

#### UI2 (UI-ICON-FOLDER-01)

```text
Use case: ui-mockup. Create exactly one original pixel-art desktop system icon for a fictional rugged tablet OS. Subject: one ordinary closed manila file folder, straight-on view, instantly identifiable as the classic file-folder silhouette. The top edge has one broad raised tab on the left and a single stepped drop to the lower right shoulder. Give the front flap one broad uninterrupted warm amber face and a simple horizontal upper rim. Rear flap and tab belong to the same folder. An upper-left cream highlight cluster, muted ochre on the narrow shaded bottom and right edge, and a single near-black contour. No open mouth, papers, badges, objects, hardware details, emblems or markings. Style: hand-placed late-1990s desktop pixels, matching a small series of chunky original system icons for a game. Use a 32 by 32 effective pixel grid with an icon silhouette 26 pixels wide and approximately 21 high, centered, enlarged by integer nearest neighbor. One logical pixel thick graphite contour, restrained two-pixel stepped corners, crisp axis-aligned pixel edges. No blur, anti-aliasing, texture, gradients or dithering. The established exact palette is #20232A deep graphite, #303941 dark slate, #4D4C44 dark gray, #77766E steel gray, #B4B19D olive gray, #F5E8C9 warm cream, #A78031 ochre shade, #E8B758 warm amber. Use graphite, cream, ochre and amber for the main forms. Match the same upper-left light direction and chunky contour for readability at 32 and 48 pixels over bright desktop blue #0A71FF. Keep roughly 10 percent transparent breathing room around the object. Actual alpha transparency outside the folder. Output one isolated square icon. No duplicate elements, text, letters, digits, logos, brands, watermark, checkerboard, framing, background card, glow or drop shadow.
```

#### UI3 (UI-ICON-BASE-HDD-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art system icon for a fictional rugged tablet OS. Subject: one desktop computer internal hard disk drive, seen straight on from the platter side, with a tall rectangular protective steel casing, clipped stepped corners, a broad single visible circular platter in the upper half, a chunky actuator arm pointing diagonally in from the lower right, and a single blocky muted amber connector at the bottom edge. The platter and actuator are part of the drive; keep the entire device silhouette contiguous and opaque, including the platter center, casing and internal dark areas. No cutout holes within the object. It should read immediately as a physical hard disk at 32 pixels. Art direction: hand-placed late-1990s desktop pixel icon, designed on a 32 by 32 logical pixel grid with a centered portrait silhouette approximately 21 pixels wide by 26 tall. One logical pixel thick graphite contour, two-pixel stepped corner cuts, upper-left light, crisp square pixel edges, restrained solid clusters of light and shade. The established exact palette is #20232A deep graphite, #303941 dark slate, #4D4C44 dark gray, #77766E steel gray, #B4B19D olive gray, #F5E8C9 warm cream, #A78031 muted ochre, #E8B758 warm amber. Steel gray and warm gray dominate; use cream highlights sparingly and reserve amber for the connector. Simple forms visible over bright desktop blue #0A71FF at 32 and 48 pixels. Keep approximately 10 percent empty space on the tightest sides. The space outside the device is actual alpha transparency. One centered drive viewed flat without perspective, no text, digits, logos, labels, screw details, texture, gradients, blur, anti-aliasing, backdrop, enclosing tile, watermark, cast shadow, checkerboard, extra objects, or presentation mockup.
```

#### UI4 (UI-ICON-USB-01)

```text
Use case: ui-mockup. Make exactly one original retro pixel-art desktop system icon for a fictional rugged tablet OS. Subject: one uncapped USB flash drive, in a straight-on top view, oriented horizontally. On the left is a short, graphite-gray rectangular plastic body with two-pixel clipped corners; on the right, a conspicuous exposed rectangular silver USB-A plug projects beyond the shoulder. Give the plug two small, blocky dark retention slots, aligned vertically and entirely opaque. Give the left body a single compact amber inset color block and a small cream highlight on its upper-left edge. The plug and casing form one solid silhouette. The compact thin horizontal profile and distinctive male plug must clearly distinguish it from an upright hard disk with a circular platter, and the charcoal body must clearly distinguish it from a yellow folder. Art direction: hand-placed late-1990s desktop pixel art in the established game icon set. Design on a 32 by 32 logical grid, target 26 pixels wide and roughly 14 high, centered. Use one logical pixel graphite contour, crisp axis-aligned pixel edges, consistent clipped corners, upper-left light and restrained solid clusters of shade. Use only #20232A deep graphite, #303941 dark slate, #4D4C44 dark gray, #77766E steel gray, #B4B19D olive gray, #F5E8C9 warm cream, #A78031 ochre shade, #E8B758 warm amber. Casing dark slate, plug light warm-gray and cream, amber as a small accent. The whole drive, including dark slot markings and casing, is fully opaque. Actual alpha transparency only outside the object. Keep approximately 10 percent transparent padding on the closest sides. It must read at both 32 and 48 pixels over bright desktop blue #0A71FF. One isolated object, no brand, USB logo, words, letters, digits, markings beyond the two plug slots, cap, lanyard, extra objects, outline frame, tile, watermark, shadows, gradients, anti-aliasing, reflections, blur, checkerboard, or mockup.
```

#### UI5 (UI-ICON-GENERIC-FILE-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art desktop system icon for a fictional rugged tablet OS. Subject: one blank vertical sheet of document paper with its upper-right corner dog-eared, representing an unrecognized file type. Straight-on view. The top-right outer silhouette follows a clean stepped diagonal down to the right edge; a single differently shaded triangular fold is visibly part of the paper. The front of the sheet is a single uninterrupted, solid and fully opaque warm-cream area. Keep the paper empty: no lines, horizontal marks, symbols, writing, question mark, letters, digits, graphics, logos, or tiny details anywhere on the sheet. Art direction: hand-placed late-1990s desktop pixels in a cohesive game icon set. Design on a centered 32 by 32 logical pixel grid, roughly 20 pixels wide and 26 pixels tall, enlarged by integer nearest neighbor. Use one logical pixel of deep graphite contour, gently clipped lower corners, strong pixel stair steps, a simple warm-gray fold and restrained edge shading. Light comes from the upper left. Use colors from the established palette only: #20232A deep graphite, #303941 dark slate, #4D4C44 dark gray, #77766E steel gray, #B4B19D warm olive gray, #F5E8C9 warm cream, #A78031 muted ochre and #E8B758 warm amber. The paper uses graphite, warm cream and warm gray; no added accent marking. High contrast against bright blue #0A71FF at 32 and 48 pixels. Keep approximately 10 percent clear padding on the closest sides. Actual alpha transparency only outside the paper silhouette; the sheet and fold are solid with no holes, transparent marks, glow or texture. One centered isolated icon, no backdrop, tile, external frame, checkerboard, drop shadow, watermark, gradients, antialiasing, blur, mockup, or second sheet.
```

#### UI6 (UI-ICON-TRASH-EMPTY-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art desktop icon for a fictional rugged tablet OS, depicting a completely empty open-top freestanding metal wastebasket. Show it nearly straight on from slightly above so the opening reads clearly as a very wide flattened oval (a broad dark interior, enclosed by a thin rim). Make the rim and open bowl occupy roughly the top 35 percent of the icon, with a simple gently tapered upright steel-gray can below and a plain blank front. The inside is empty and dark slate, with enough solid dark visible space to hold two small paper wads in a separate later state. The outline is contiguous, all areas inside the silhouette including the dark interior are opaque. No lid, handle, recycling mark, decorations, stripes, letters, logos, bags or trash. Same original game desktop icon set as a graphite and warm-cream folded paper, amber folder and rugged steel drive: authentic hand-placed late-1990s-style pixel art on an effective 32 by 32 grid, silhouette approximately 24 pixels wide by 26 tall. One logical pixel graphite outline, restrained blocky stepped corners; crisp grid, upper-left highlight and lower-right shading. Use only palette colors #20232A deep graphite, #303941 dark slate, #4D4C44 dark gray, #77766E steel gray, #B4B19D warm olive gray, #F5E8C9 warm cream, #A78031 muted ochre and #E8B758 warm amber. Mainly use steel gray and warm olive gray, graphite and slate for the interior and contour, pale cream only as a small highlight. Center one object with approximately 10 percent clear margin on the closest edges. Keep everything readable at 32 and 48 pixels against bright blue #0A71FF. Actual alpha transparency outside the silhouette, fully opaque inside. No outside frame, background tile, glow, cast shadow, gradient, anti-aliasing, noise, texture, checkerboard, other objects, watermark or mockup. Output one isolated icon.
```

#### UI7 (UI-ICON-TRASH-FULL-01)

```text
Use case: stylized-concept. Generate only one compact horizontal cluster of two small crumpled off-white paper wads as the artwork layer for the full state of a retro desktop wastebasket icon. The two wads sit side by side on the same level, almost touching, with one slightly lower than the other. Each has an irregular compact silhouette with corners jutting out, and one broad shaded facet for a visible paper crease. Show them from slightly above, in plain warm cream paper with subdued warm olive-gray faces and a small steel-gray crevice. Upper-left light. Reuse only #F5E8C9 warm cream, #B4B19D warm olive gray, and #77766E warm steel gray. Limit the whole combined cluster to an effective pixel grid of approximately 14 pixels wide by 6 pixels high, enlarged by integer nearest neighbor, in the same chunky late-1990s desktop pixel-art style as a graphite-outlined metal wastebasket. The paper objects are fully opaque, and actual alpha transparency surrounds them. They are meant to be composited into the dark opening of a wastebasket and must remain clear when tiny. No bin or container, no separate props, no text, writing, logos, outer frame, checkerboard, cast shadows, glow, gradients, anti-aliasing, paper texture or mockup. Center this single two-wad artwork layer.
```

#### UI8 (UI-ICON-MEMO-FILE-01)

```text
Use case: stylized-concept. Produce only one isolated artwork layer of sparse marks for the front of a tiny blank-paper memo file icon. The layer contains exactly three separate chunky horizontal dark slate strokes of different lengths, left-aligned and spaced apart, standing for abstract typing, and exactly one short hand-drawn red underline below those strokes. The gray strokes are simple solid bars with no characters. The red underline has a subtle natural upward sweep toward its right tip, made from connected square steps. It is a single unbroken line, with no cross, checkmark, circle, writing or symbol. Keep legibility on warm cream paper when composited down to a logical 13 by 9 pixel region: the gray strokes should each be one logical pixel thick and the red stroke should be visibly bold, one to two logical pixels thick. Crisp chunky retro late-1990s game desktop pixel art with solid marks and no antialiasing. Use only #303941 graphite-slate for the three bars and #B53E43 warm brick red for the underline. The marks themselves are opaque and everything between and around them is actual alpha transparency. Do not draw the paper, any backdrop or card, notebook, text, letters, numbers, logo, shadow, gradients, framing, checkerboard, mockup, or additional objects. Output one centered marks layer.
```

#### UI9 (UI-ICON-MEMO-READONLY-01)

```text
Use case: stylized-concept. Generate exactly one tiny closed padlock artwork layer, to be placed at the lower right on warm cream paper in a retro pixel-art file icon. Straight front view. A prominent chunky inverted-U dark graphite shackle rises above a solid small muted amber rectangular lock body. The open area enclosed by the shackle is actual transparent alpha through to the paper behind it. Body has a one-pixel graphite contour, a simple cream upper-left highlight and one solid dark keyhole accent. Tiny logical grid approximately 7 pixels wide by 7 pixels high. Prioritize the familiar lock silhouette and broad readable blocks over detail. Use only #20232A graphite, #303941 slate, #E8B758 warm amber, #A78031 muted ochre and #F5E8C9 warm cream. Sharp late-1990s-style chunky pixel edges, light from upper left, flat front. Actual alpha transparency surrounds the padlock; the lock body itself must be opaque. Draw only the lock, with no paper, document, card, badge plate, surrounding outline frame, chain, key, letters, digits, logo, checkerboard, cast shadow, texture, blur, gradients, antialiasing, or mockup.
```

#### UI10 (UI-ICON-MEMO-APP-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art system icon representing a memo application for a fictional rugged tablet OS. Subject: a small physical top-bound notepad with a thick dark slate back cover, a warm cream stack of paper, and two broad visible charcoal binding loops along the flat top edge, paired with one chunky brick-red marker pen resting diagonally along its right side. The pen nib points toward the lower left and the capped rear end toward the upper right. The notebook has substantial binding and page-stack thickness with a stepped silhouette; use compact recognizable object shapes, no folded paper corner. The notepad page has at most two short abstract slate bars and no letters or marks resembling writing. The red pen style is simple: warm brick-red barrel #B53E43, coral red upper-left highlight #DE6861, oxblood shade #732C36, dark graphite nib, no brand, no extra decorative detail. The app mark should visibly differ from a single memo document sheet while looking like the same icon series. Draw as crisp hand-placed late-1990s game desktop pixel art, one logical pixel of graphite contour, upper-left lighting, gently stepped corners, broad solid shapes. Compose on a centered 32 by 32 logical grid with content approximately 25 by 26 logical pixels, about 10 percent empty margin on closest sides. Use only #20232A, #303941, #4D4C44, #77766E, #B4B19D, #F5E8C9, #A78031, #E8B758, #B53E43, #DE6861 and #732C36. Strong contrast over bright blue #0A71FF at 32 and 48 pixels. Actual alpha transparency outside object silhouettes; the notebook pages, cover, and marker barrel must remain completely opaque, especially flat areas. No enclosing tile or frame, background, cast shadow, gradients, checkerboard, antialiasing, texture, blur, text, letters, numbers, watermark, badge, or other objects. Output one isolated square icon.
```

#### UI11 (UI-ICON-MEMO-PEN-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art toolbar icon: a single thick red felt-tip drawing pen, ready to use, diagonally oriented from lower-left pointed writing nib to upper-right blunt rear end at about 48 degrees. Match the simple red pen of a retro memo app: a large warm brick-red barrel #B53E43 with a bold coral #DE6861 strip on the upper-left-facing edge, deep oxblood #732C36 shading on its lower-right edge, a short dark graphite pointed nib, and one neat dark seam near the rear cap. The rear cap is part of the pen, not another object. Make the nib distinctly tapered so it instantly reads as a pen used to draw, rather than a rectangular stick. No separate ink stroke, signs, text, letters, digits, logo, tiny clip detail, fancy trim, surface texture or other objects. Crisp hand-placed late-1990s-style desktop pixels with one logical pixel of #20232A graphite outline, restrained square-stepped corners, a solid body and simple forms. Use only #20232A, #303941, #77766E, #B4B19D, #F5E8C9, #B53E43, #DE6861 and #732C36. One centered diagonal silhouette on a 32 by 32 logical square, longest extent around 26 pixels, nearest-neighbor style, about 10 percent transparent margin on the closest sides. Upper-left lighting. Strong contrast over bright blue #0A71FF at both 32 and 48 pixels. The whole pen and nib are solid and opaque; genuine alpha transparency outside. No background color, tile, frame, shadow, gradient, blur, antialiasing, watermark, checkerboard or mockup.
```

#### UI12 (UI-ICON-MEMO-ERASER-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art toolbar icon for an eraser tool in a fictional rugged tablet OS. Draw one classic block eraser as a short broad solid beveled rectangular rubber block, seen in shallow three-quarter view so the solid top, long front side, and angled right end are immediately legible. Its long axis is almost horizontal, rising about 20 degrees toward the upper right. One end is coral-red rubber, the other section is a plain warm cream sleeve with a single broad division between the two materials. The left/top-facing side uses the series' muted coral highlight #DE6861, warm brick #B53E43 and muted warm cream #F5E8C9, with deep oxblood #732C36 or warm slate shade on the lower-right surface. Use the same established palette #20232A, #303941, #4D4C44, #77766E, #B4B19D, #F5E8C9, #B53E43, #DE6861 and #732C36. The iconic short broad silhouette is distinct from the set's long diagonal brick-red felt-tip pen. Crisp hand-placed late-1990s desktop pixels, flat contiguous clusters, one logical pixel of graphite outline, gently stepped corners and upper-left light. Design on a 32 by 32 centered square grid with longest extent around 26 logical pixels and around 10 percent transparent margins on the closest sides. Strong contrast over bright blue #0A71FF at 32 and 48 pixels. The whole eraser is fully opaque, including the sleeve. Actual alpha transparency outside the object. No text, writing, embossed detail, logo, digits, pencil, paper, eraser debris, glow, gradient, blur, antialiasing, checkerboard, backdrop, tile, frame, shadow, watermark, or extra objects. Output one isolated object.
```

#### UI13 (UI-ICON-UNDO-01)

```text
Use case: ui-mockup. Generate exactly one original retro pixel-art toolbar icon for Undo, a single broad curved arrow that turns back and points LEFT. Make the action obvious: the large triangular arrowhead sits at the left and its point faces directly left; a thick horizontal shaft extends right from it, then smoothly stair-steps into a rounded 180-degree hook on the right and ends at the lower right. Keep the hook's opening spacious and limit the symbol to one continuous arrow. Side-on flat view, centered silhouette, no circle or enclosing shape. The arrow itself is fully opaque, with warm cream and olive-gray surfaces, a dark graphite one-logical-pixel contour and a restrained upper-left cream highlight. Use only established set colors #20232A deep graphite, #303941 dark slate, #4D4C44 dark warm gray, #77766E steel gray, #B4B19D warm olive gray and #F5E8C9 warm cream. Hand-placed late-1990s game desktop pixel style, clean stair steps and blocky edge clusters, no gradients, antialiasing, blur, texture or extra objects. Design as a 32 by 32 logical-pixel square with the longest occupied dimension approximately 26 pixels; actual alpha transparency outside the arrow including the open center of the hook. Clear contrast over bright blue #0A71FF at 32 and 48 pixels. No letters, digits, labels, logos, wallpaper, backdrop, checkerboard, tile, exterior frame, watermark, cast shadow, mockup or multiple arrows.
```

#### UI14 (UI-ICON-NEW-FILE-01)

```text
Use case: stylized-concept. Generate exactly one isolated small addition-plus glyph artwork layer for a retro game desktop New File icon. The glyph is a thick upright, perfectly symmetric geometric plus, like a short equal-arm cross made of square pixels. One horizontal arm and one vertical arm, all four tips squared and aligned. The interior is solid muted ochre-amber #E8B758, surrounded by a one-logical-pixel deep graphite #20232A contour. Use only these two colors. The glyph will be overlaid on the lower right of a blank warm cream document and must read at just 7 by 7 logical pixels. Make the interior cross at least one logical pixel thick after the outline. Flat orthographic view, hard square edges, late-1990s pixel desktop aesthetic. The entire glyph is opaque. Actual alpha transparency surrounds it. Do not draw the document, a button, a background, enclosing shape, backing plate, side effects, UI, other icons, text, letters, digits, logo, gradient, antialiasing, checkerboard, shadow or mockup.
```

#### UI15 (UI-ICON-SAVE-01)

```text
Use case: ui-mockup. Create exactly one original retro pixel-art toolbar Save icon for a fictional rugged tablet OS. Subject: one chunky straight-down arrow entering one wide, shallow open save tray beneath it. Arrow ends in a conspicuous central triangular point pointing down. Give the tray a broad low horizontal base and two short raised sides, like a simple U-shaped receptacle. Front-on flat icon with only a hint of a shaded front lip. The arrow and tray should be clearly distinct forms with enough open negative space to read at 32 pixels. No floppy disk motif, no hardware disks, cloud, lettering, badges, or second arrow. Use warm cream and warm olive gray for the arrow, dark slate with a restrained amber lower edge for the tray, and the same deep graphite one-logical-pixel contour on both. Use only #20232A, #303941, #4D4C44, #77766E, #B4B19D, #F5E8C9, #A78031 and #E8B758. Light from the upper left, solid broad shade blocks and crisp hand-placed late-1990s desktop pixels, no fine details. Center the grouped symbol on a 32 by 32 logical grid with a longest dimension around 26 pixels, around ten percent clear margin on the closest sides. Actual alpha transparency outside and between the forms; the arrow and tray themselves are opaque. Strong contrast against bright blue #0A71FF at both 32 and 48 pixels. No background, enclosing card, frame, shadow, glow, gradients, blur, antialiasing, texture, checkerboard, watermark, logos, digits, text or mockup. Output one isolated square icon.
```

#### UI16 (UI-ICON-WARNING-01)

```text
Use case: ui-mockup. Create exactly one original warning icon for a retro pixel-art game tablet OS. Front-on, one upright, equilateral-looking warm amber warning triangle with a broad solid face, subtly squared-off corners and a continuous deep graphite contour. At its center is only the familiar warning pictogram: a thick dark vertical rectangle and a separate small dark square dot underneath it, with at least one clean amber pixel row of separation at the native icon size. The bar and dot are geometric blocks like a drawn exclamation sign, no typeset character or font. Use a small warm cream highlight on the upper-left sloping edge and a narrow muted ochre shaded bottom and right edge. Palette strictly #20232A deep graphite, #303941 dark slate, #F5E8C9 warm cream, #A78031 muted ochre and #E8B758 warm amber. The triangle face and dark warning marks are fully opaque and flat. Actual alpha transparency exists only outside the triangular sign. Hand-placed late-1990s-style chunky desktop pixels, one logical pixel of graphite outline, crisp regular step edges, broad solid clusters, initial design on a 32 by 32 logical-pixel square with longest extent about 26 pixels. Center vertically and horizontally, leave about 10 percent transparent margin on closest sides, high contrast at 32 and 48 pixels against bright blue #0A71FF. No additional pictogram, letters, numbers, labels, logos, enclosing frame, circular backing, tile, checkerboard, cast shadow, glow, gradient, blur, antialiasing, texture, watermark or mockup. Output one isolated warning triangle.
```

## 2026-12-14 — Drone overhead alert icons

Exact prompts, reference inputs and parameters: `design/ui/drone-status-prompts-2026-12-14.json`. The tool is OpenAI's built-in image_gen; the exact model version, seed and internal sampling parameters are not disclosed. There is no separate negative-prompt parameter; the exclusions are written in the prompt. Every request asked for a transparent background at 1024 × 1024; every actual output is a 1254 × 1254 RGBA PNG.

| Asset ID | Model and version | Prompt and parameters | Status and reason | Hand edits | File and use |
|---|---|---|---|---|---|
| DRONE-STATUS-SUSPICIOUS-01 | OpenAI image_gen; version not disclosed | Same ID in the JSON above; transparent_background=true; no reference image | Superseded by the corrected version; it still had slight fill-colour differences and the wrong size | None; only an archive thumbnail saved | design/rejected/drone-suspicious-first-thumb.png; not used |
| DRONE-STATUS-SUSPICIOUS-02 | OpenAI image_gen; version not disclosed | Same ID in the JSON above; input: the first-version question mark, with a request to remove the texture and the colour differences | Accepted (confirmed by me on 2026-12-16: I looked at it in the game and accepted it as it looks now); known shortcomings: the flat-colour fix did not fully take effect, and the size is still 1254 × 1254, not the requested 1024 × 1024 | None; the original was copied | design/ui/drone-suspicious-v01.png; on 2026-12-14 copied for the game as `godot/assets/ui/drone_suspicious.png` (pixels unchanged), shown above the drone's head when it is suspicious |
| DRONE-STATUS-DISCOVERED-01 | OpenAI image_gen; version not disclosed | Same ID in the JSON above; matched in shape to the corrected question mark | Accepted (confirmed by me on 2026-12-16: I looked at it in the game and accepted it as it looks now); known shortcomings: still slight colour differences, and the size is still 1254 × 1254, not the requested 1024 × 1024 | None; the original was copied | design/ui/drone-discovered-v01.png; on 2026-12-14 copied for the game as `godot/assets/ui/drone_discovered.png` (pixels unchanged), shown above the drone's head in its discovered state |

## 2026-12-16 — Drone gunshot

Model: Stable Audio 3 Small SFX (Stability AI, UK), local ComfyUI. Claude read the prompts, seeds and settings from the workflow ComfyUI writes into each output FLAC, so they are exact. The settings are the same for every run: 12 steps, CFG 1.0, lcm, simple, batch 2, length set to 1.2 s (the files are actually 1.30 s). At CFG 1.0 the negative prompt has no effect (see the note below the SFX rows above), so the negative prompts below are only recorded as they were and do not affect the result.

| Asset ID | Model and version | Prompt and parameters | Status and reason | Hand edits | File and use |
|---|---|---|---|---|---|
| SFX-DRONE-GUNSHOT-V01 (`00162`–`00167`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt / negative A32. Seed 907642672243603 (`00162`–`00163`), seed 114514 (`00164`–`00167`; `00166`/`00167` are re-runs of `00164`/`00165`, and the decoded audio is identical) | Rejected. It sounded "like shooting little candy pellets": too light and too thin, not like a real gun. I decided to base it on the sound of a 9mm pistol round instead | None | Not used |
| SFX-DRONE-GUNSHOT-V02 (`00168`–`00169`) | Stable Audio 3 Small SFX, local ComfyUI | Prompt / negative A33. Seed 114514 | **Accepted: `00168`** (I said "this is much better, use this one"; confirmed by me on 2026-12-16: it is the first file of this batch, `00168`). `00169` was not used | The original FLAC is unchanged. The OGG the game uses: Claude trimmed it with ffmpeg to 0.80 s with a 0.05 s fade-out at the end and converted it to Vorbis (q6, 44.1 kHz stereo). Why: Claude measured the volume every 50 ms, and at 0.8 s it is already below −80 dB; near the end of the file (1.10–1.25 s) there is still a small blip of noise (about −59 dB), which is cut off | `design/sfx_sound/sfx_drone_gunshot.flac` (original file); `godot/assets/audio/sfx_drone_gunshot.ogg`; wired into the game on 2026-12-16: played once for every shot the drone fires (`shot_fired`), from `Visual/GunVisual/Gunshot` in `patrol_drone.tscn`; a copy of the original file is also saved in my local asset library as a "9mm gunshot" sound effect (not in this repo) |

**A32** — positive
```text
one single gunshot, small caliber, short dry crack, quick tail
```
Negative
```text
multiple shots, burst, automatic fire, echo, long reverb, music, voice, laser, whoosh
```

**A33** — positive
```text
one single 9mm pistol gunshot, loud, punchy, sharp crack with a deep thump
```
Negative
```text
multiple shots, burst, automatic fire, echo, long reverb, music, voice, laser, whoosh, toy, cap gun, airsoft, thin, weak
```

### 2026-12-17 — Test door and electronic keypad lock

My own words (shared by both items, translated from Chinese): "Right, I plan to first make a door with a lock, and then a door lock with a display and a 9-digit code, a lock like the one in the picture plus a display, so that when the player faces the door and presses F to interact, this lock is shown; once the player has cracked the code, they can enter it into this lock and then click the door handle to simulate opening the door. That is my idea. So I think I need two separate pieces: one is the model of the lock plus the LED, the other is the model of the door. Make both models for me in Blender."

| Asset ID | Tools, settings and source | Choice, hand edits and use |
|---|---|---|
| PROP-SERVICE-DOOR-01 | Codex (GPT-6) driving local Blender 5.2.2 LTS; basic shapes, bevels and separate materials. Door leaf 0.98 × 2.092 m, hinged on the left. My words are above; no image-model input, negative prompt or random seed. | Appearance awaiting my confirmation. No hand edits. Candidate model for the test door; the GLB is at assets/props/service_door.glb. |
| PROP-KEYPAD-LOCK-01 | Codex (GPT-6) driving local Blender 5.2.2 LTS. Housing 0.154 m wide and 0.37 m tall, ten number keys, nine LED digit marks, a separate handle pivot. My words are above; no image-model input, negative prompt or random seed. | Appearance awaiting my confirmation. No hand edits. Candidate lock model for the Locke test door; the GLB is at assets/props/keypad_lock.glb. |
| PROP-KEYPAD-LOCK-01 revision 2 | Codex (GPT-6) with local Blender 5.2.2 LTS. My words (translated): "Change the keypad lock: its LED display should show only 4 digits; yours looks like it shows a great many." Four digit marks, centred, 26 mm apart, 17 mm wide and 2.8 mm tall. No random seed, negative prompt or image input. | The original had too many digit marks; revised from my feedback, appearance awaiting confirmation; no hand edits. Overwrote the GLB and the source file at the same paths, re-imported and checked the counts, and rendered a preview. |

### 2026-12-17 — Patrol drone idle animation

| Asset ID | Source and generation settings | Edits, use and status |
|---|---|---|
| DRONE-PATROL-IDLE-V05 | The v04 model. Codex (GPT-6) operating Blender 5.2.2 LTS, baked frame by frame; no negative prompt or seed. My full words and the parameters: `design/item_resource/drone_patrol/drone_patrol_rotors_v05.md` | I specified the turning, the lights switching on and off, and the acceptance. A hard cut in the material was fixed on export; rotors at 120 RPM. Used in patrol_drone.glb; a runtime check in Godot 4.7.2 passed; appearance awaiting my review. |

### 2026-12-18 — Test door and handle animations

My own words (translated from Chinese): "OK, very simply: click the door handle once and it turns. And when the door is closed and hears the unlock signal, it opens; when it is open, it closes when the main character presses F to close it. Just make the animations first."

| Asset ID | Tools and parameters | Edits and result |
|---|---|---|
| PROP-KEYPAD-LOCK-01 animation revision | Codex (GPT-6) and Blender 5.2.2 LTS, 24 fps, keyframes on the original model, no random seed or negative prompt. | HandleTurn presses the handle down 25° and returns it, 10/24 s in total. HandleRattle shows a wrong entry with two small presses of 5° and 4°, 8/24 s in total. Used in test_door.tscn; runtime check passed; range of motion awaiting my review. |
| PROP-SERVICE-DOOR-01 animation revision | Codex (GPT-6) and Blender 5.2.2 LTS, 24 fps, keyframes on the original model, no random seed or negative prompt. | DoorOpen opens the door 90° about the left hinge, towards the side the lock is on; DoorClose goes from the same open pose back to the closed pose. 18/24 s each. Used in test_door.tscn; runtime check passed; range of motion awaiting my review. |

### 2026-12-18 — Backpack app icon

| Asset ID | Source and generation settings | Edits, use and status |
|---|---|---|
| UI-ICON-BACKPACK-APP-01 | OpenAI's built-in image generation tool (in Codex); the exact model version, seed and sampling parameters are not disclosed; transparent_background=true; one generation, 1254 × 1254; my own words and the original prompt: `design/ui/backpack-app-v01.md`. | Accepted (I confirmed this version on 2026-12-20). The original was aligned to a 32 × 32 pixel grid (subject 23 × 26), quantized to 7 colours of the existing palette and enlarged 8× with nearest-neighbour. 256 × 256 PNG, alpha 0/255; checked at 32 and 48 pixels on a bright blue background. Source image and notes in design/ui/; the game copy godot/assets/ui/backpack_app.png is wired in through the backpack's app info `computer_system/apps/inventory/inventory_app_info.tres`, and the backpack on the desktop and in This PC shows it (2026-12-20). |

### 2026-12-20 — Locke decryption system icon

| Asset ID | Source and generation settings | Edits, use and status |
|---|---|---|
| UI-ICON-LOCKE-APP-01 | OpenAI's built-in image generation tool (in Codex); the exact model version, seed and sampler are not disclosed; transparent_background=true; one generation, 1254 × 1254; the prompt was written by Claude Code (Claude Opus 5.5) at my request and submitted by me word for word: `design/ui/locke-app-v01.md` (full prompt). | Accepted (I confirmed this version on 2026-12-20). Aligned to a 32 × 32 pixel grid (subject 23 × 26), 7 colours of the existing palette, enlarged 8× with nearest-neighbour; 12 logical pixels inside the waveform were filled in and the waveform was checked to be connected. 256 × 256 PNG, alpha 0/255; checked at 32 and 48 pixels on a bright blue background. Source image and notes in design/ui/; the game copy godot/assets/ui/locke_app.png is wired in through Locke's app info `computer_system/apps/locke/locke_app_info.tres`, and Locke in This PC and on the desktop shows it (2026-12-20, wired in by Claude). |

**About the Delta X sections below:** in my working folder the Delta X folder name and some file-name suffixes are in Chinese; here they are given in English (`delta_x/`, `_parts`, `_combined`, `_exterior_parts`, `_preview`). The "adjacent Chinese log" files are not in this upload.

## Asset log — Delta X visual study

| Asset ID | Model & version | Prompt / negative / seed / size / settings | Outcome + reason | Edits | Where used |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-01 (2026-12-21) | Codex (OpenAI GPT-6.2-sol) + local Blender 5.2.2 LTS (Python) | User request: “Make an AREX Delta X pistol model for me based on online photos and the models we already downloaded. I want to see your result. Reference the pistol body photos, without external sight or under-mounted light, and make the appearance as similar as possible.” Exact Chinese in design/item_resource/delta_x/delta_x_v01.md. User photos and public exterior photo; TastyTony P226 colour comparison only (CC BY 4.0). No additional generative model, seed or negative prompt. | Candidate, awaiting user review; stylized low-poly visual mesh. | v01 modeled and exported; v02 adjusted colours and camera. GLB reimport: 1 mesh, 2,784 triangles, 6 materials; reviewed two views. | design/item_resource/delta_x/delta_x_v01.blend and delta_x_v02.blend; Godot integration pending. |

| DELTA-X-VISUAL-02 (2026-12-21) | Codex (OpenAI GPT-6.2-sol) + local Blender 5.2.2 LTS, Python | User feedback: “You made it look completely unlike the reference.” Original exterior photo and prior visual references; manual mesh and procedural game texture (seed 19). | v03 and v04 candidate; previous visual not accepted. | Rebuilt silhouette and decorative surfaces; v04 reduced brightness and refined the visual texture layer. Reimport verified one mesh, 5,484 triangles and seven materials; reviewed two angles. | design/item_resource/delta_x/delta_x_v03.blend and delta_x_v04.blend. |

| DELTA-X-VISUAL-03 (2026-12-21) | Codex (OpenAI GPT-6.2-sol) + local Blender 5.2.2 LTS Python | User criticized the slide silhouette, overly wide trigger region, short upper silhouette and missing front visual marking. Exact Chinese in design/item_resource/delta_x/delta_x_v05.md. | Candidate, awaiting review. | Adjusted visual proportions, darkened decorative slide contrast, added a flat front circular surface graphic. Reimport verified 1 static mesh, 5,536 triangles, 9 materials. | design/item_resource/delta_x/delta_x_v05.blend and GLB preview. |

| DELTA-X-VISUAL-04 (2026-12-21) | Codex (OpenAI GPT-6.2-sol) + local Blender 5.2.2 LTS Python | User requested the previously agreed cosmetic game components to be made as separate meshes and presented together. Exact request in design/item_resource/delta_x/delta_x_v06_parts.md. Photo 06 and user exterior references; original stipple seed 42. | Candidate awaiting user review. | New seven-part exterior art model; v06 arrangement, v07 combined presentation. Reimport verified seven mesh objects, 2,740 triangles, seven materials. | design/item_resource/delta_x/delta_x_v06_parts.blend and delta_x_v07_combined.blend, GLB preview only. |

## Asset log — modular visual prop revision

| Asset | Tools | Request and settings | Status | Contribution and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-08 (2026-12-21) | Codex GPT-6, local Blender 5.2.2 LTS, Python | Regroup the game prop with one continuous lower silhouette, separate exterior details, individual side views and a combined view. Full user wording and settings in the adjacent Chinese log. Workbench orthographic, 864 × 620 and 1260 × 880. No new seed or negative prompt. | Candidate for visual review | User specified grouping. Codex checked local example asset node names, remodeled surfaces from v07 and reimported the static GLB. 8 meshes, 3508 triangles, 7 materials. | design/item_resource/delta_x/delta_x_v08_exterior_parts.blend and adjacent GLB. Design review only. |

## Asset log — visual prop width revision

| Asset | Tools | Request and settings | Status | Work and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-09 (2026-12-21) | Codex GPT-6 and local Blender 5.2.2 LTS | Narrow upper and lower shells, close their visible gap, extend the cosmetic barrel backwards and remove the enlarged front collar. User also mentioned an internal block and future accessories. Full request and render settings in adjacent Chinese log. No new seed or negative prompt. | Candidate awaiting review | Codex edited v08 and rendered orthographic comparisons. Shaded stripes only, no mechanical interface. Static GLB reimport confirmed 8 meshes, 4648 triangles and 7 materials. | design/item_resource/delta_x/delta_x_v09_exterior_parts.blend, adjacent GLB and v09_preview. |

## Asset log — lower silhouette and grip

| Asset | Tool | Request and settings | Status | Work and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-10 (2026-12-21) | Codex GPT-6 and local Blender 5.2.2 LTS | Narrow the upper edge in front view, widen the grip only across its thickness, reduce the mid-frame band and the guard width, and leave the front-end setback aside. Exact wording and render settings in adjacent Chinese log. No new seed or negative prompt. | Candidate | Codex edited the v09 art mesh, checked matched views and corrected the forward lower edge. Reimport: 8 meshes, 6872 triangles, 7 materials. | design/item_resource/delta_x/delta_x_v10_exterior_parts.blend and adjacent GLB, visual review only. |

## Asset log — grip silhouette revision

| Asset | Tool | Request and settings | Status | Work and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-11 (2026-12-21) | Codex GPT-6, Blender 5.2.2 LTS, Python | Fill out the circled rear grip contour below the thumb recess, progressively lower down, and reduce the height of the upper shell. Full request and render settings in adjacent Chinese log. No new seed or negative prompt. | Candidate | User marked the problem area. Codex edited v10, rendered fixed-camera side views and reimported the GLB. 8 meshes, 7580 triangles, 7 materials. | design/item_resource/delta_x/delta_x_v11_exterior_parts.blend and adjacent GLB. |

## Asset log — angular grip outline and slide window

| Asset | Tools | Request and settings | Status | Work and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-12 (2026-12-21) | Codex GPT-6, local Blender 5.2.2 LTS and Python | Straighten the marked rear grip into angled, vertical and finishing segments, lengthen the displayed magazine and represent the ejection window. Original request including the internal-mechanics question and render settings in the adjacent Chinese log. No new seed or negative prompt. | Candidate | User defined the silhouette. Codex revised the existing game art, added a closed surface panel and checked individual and assembled views. GLB reimport: 8 meshes, 8100 triangles, 7 materials. | design/item_resource/delta_x/delta_x_v12_exterior_parts.blend and adjacent GLB. |

## Asset log — recessed exterior surface

| Asset | Tool | Request and settings | Status | Work and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-13 (2026-12-21) | Codex GPT-6, Blender 5.2.2 LTS and Python | Check the terminology and replace the painted exterior detail with visible depth and angular transitions. Original wording, source links and settings in the adjacent Chinese log. No seed or negative prompt. | Candidate | Codex removed the v12 overlay and reshaped the closed exterior. Same-angle, single-color and grazing-angle views checked. GLB reimport 8 meshes, 10588 triangles, 7 materials. | design/item_resource/delta_x/delta_x_v13_exterior_parts.blend and adjacent GLB. |

## Asset log — stepped exterior prop surface

| Asset | Tool | Request and settings | Status | Work and verification | Location |
|---|---|---|---|---|---|
| DELTA-X-VISUAL-14 (2026-12-21) | Codex GPT-6, local Blender 5.2.2 LTS and Python | Show a lower rectangular form with distinct top and side planes in place of the sloping appearance. Exact original and render settings in adjacent Chinese log. No new seed or negative prompt. | Candidate | Codex modeled the cosmetic planes on the existing solid recess and checked them in single-color view. Reimport: 8 meshes, 10632 triangles, 7 materials. | design/item_resource/delta_x/delta_x_v14_exterior_parts.blend and GLB. |
