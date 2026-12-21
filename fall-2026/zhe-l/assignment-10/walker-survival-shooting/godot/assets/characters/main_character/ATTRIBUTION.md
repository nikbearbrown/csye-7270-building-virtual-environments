# Main character model and tablet animations

- **Model and skeleton:** made on commission for this project (a rigged character a friend built from my character sheet), used with permission. The Blender source files are not in the project (they exceed 25 MB); they are kept outside the repository.
- **Animation:** keyframed in the working copy `xz_anim2.blend` of the source file. I posed the one-hand hold, the tablet stow position and the two-hand hold; Claude Code (Claude Opus 5.5) made the in-between frames, the fingers and the right-hand grip point in Blender at my request.
- **Export:** with `tools/blender/export_main_character.py` from the working folder (headless Blender 5.2.2, glTF binary). Animation clips: `tablet_hold_hip`, `tablet_raise_one_hand`, `tablet_hold_one_hand`, `tablet_raise_two_hand`, `tablet_hold_two_hand`. The textures next to the `.glb` were extracted from it by Godot at import.
- **Import settings:** in `main_character.glb.import` the keyframe optimizer of the `AnimationPlayer` is turned off (`"nodes"` -> `"PATH:AnimationPlayer"` -> `"optimizer/enabled": false`), otherwise Godot deletes the few frames that overshoot and settle back. Every animation is non-looping.
- **Licence:** copyright belongs to me (the commissioner); it may not be used outside this project.
- Checked on: 2026-11-22.
