# Downfall · Assignment 9

**When does an enemy stop chasing?** This layer of the Assignment 2 extraction RPG makes the existing enemy state machine observable. The enemy code predates A9. A9 adds F3, deterministic checks, timing probes, four standalone exercises and a recorded walkthrough. The starting snapshot was 83c160f8. See [the specification](CHANGE-BRIEF.md) and [evidence](TEST-REPORT.md).

## Run

Use official Godot 4.7.2 on Windows. From this directory in Git Bash set GODOT to the absolute path of the console executable, using forward slashes.

```bash
"$GODOT" --headless --path . --import
"$GODOT" --path .
```

The first import of the full game can take several minutes. Start a contract and press **F3** in the field. The recording uses Forward+ on D3D12. Left click to move or attack, Space to dodge, E to interact, Z/X to rotate, wheel to zoom and Esc for the menu.

- Cyan is idle, orange is chasing, green is returning. Labels show the state, current aggro and a ten-segment bar.
- The circle shows base perception and the wedge depicts the 16 m cone. Walls, concealment and modifiers can change actual detection. The grey ring marks the leash. Gold and violet mark the post trigger and release distances. Yellow traces the current navigation route.
- Walk towards the mine patrol and back away. Compare that with overlapping fields of view in the city. Crossing the sense ring alone does not end pursuit.

## Learn and verify

Open [the lab handout](teach/TUTORIAL.md) and either standalone project in teach/. Use the matching engine. The greybox labs use the compatibility renderer. The game retains its own renderer.

```bash
bash scripts/check-teach.sh
bash scripts/run-test.sh test_a9_overlay.gd 60 420
for t in tests/test_a9_r*.gd; do bash scripts/run-test.sh "${t##*/}" 60 420; done
bash scripts/a9-cost.sh
bash scripts/run-baseline.sh local 8
```

The teaching matrix succeeds only for assertion failures in all four starter runs and passing solutions. The budget verdict is printed separately from the script exit status. See [known limitations](TEST-REPORT.md), [debugging](teach/DEBUGGING.md), [teaching report](teach/REPORT.md) and [licence](teach/LICENSE.md).

## Film

[Shot list](youtube/claude-liam-downfall-walkthrough/SHOTLIST.md) · [Script](youtube/claude-liam-downfall-walkthrough/RIFF.md) · [Capture manifest](youtube/claude-liam-downfall-walkthrough/coverage.json). Scripted play. No learner tryout. [Watch the A9 film on YouTube](https://youtu.be/tBC2cBmmTzo).

Local master file `claude-liam-downfall-walkthrough.mp4` · SHA-256 `32d3e855f0d9d693df8d3b1ba55fc51cd4d06637db8679020b675e7b6d7c19ab`. See [the final QC report](youtube/claude-liam-downfall-walkthrough/_qc/REPORT.md).
