# Portraits: sources (A10, run 3, 2026-12-12)

Zhefan Zhang's generated art from Assignment 8 (generated with Gemini; added on branch `zhefan-z/assignment-8` in
commit `b19d56d8d`, 2026-11-22). The sources are not in this branch: they were read with `git show` (binary-safe,
without checking that branch out, and without touching `assignment-8/` on this branch) into a scratch folder outside the
repository, then baked once by `tools/key_portraits.gd` into the small keyed PNGs here. Only the outputs are committed.

All five sources are RGB PNGs with no alpha, on a green screen. Source path on that branch, for every row:
`zhefan-z/assignment-8:fall-2026/zhefan-z/assignment-8/pitch/art/<file>`.

| Output (here) | Source file | Source blob | Source SHA-256 | Crop (x, y, w, h) | Output size |
|---|---|---|---|---|---|
| `witch_curious.png` | `witch_expressions.png` | `229886d9bee9b0503d59b0afece5f332f920866e` | `7e3e7e52…520ebf` | 128, 0, 768, 768 (top row, 1st) | 128 × 128 |
| `witch_determined.png` | `witch_expressions.png` | (same) | (same) | 1152, 0, 768, 768 (top row, 2nd) | 128 × 128 |
| `witch_victorious.png` | `witch_expressions.png` | (same) | (same) | 128, 1024, 768, 768 (bottom row, 1st) | 128 × 128 |
| `witch_title.png` | `witch_fullbody_smile.png` | `3efdefe4df81dc2ae902fab86e6429fc0afccc33` | `286764d2…2be97b` | 166, 0, 1419, 2388 (subject's bounding box) | 190 × 320 |
| `wolf_snarl.png` | `wolf_snarl.png` | `d1a473e9ded82bd2c3b4bbbd594c0d38a0eb7bd9` | `0788f84a…2fc5` | 172, 528, 1607, 1607 (bounding box, square) | 128 × 128 |
| `wolf_calm.png` | `wolf_calm.png` | `de85ed1eb079782d1c16969de1bf785f24394188` | `53c773e0…f31c` | 9, 249, 1782, 1909 (bounding box, met the edge) | 128 × 128 |

Not used: `witch_fullbody_talk.png` (blob `c7587c954aa312409b1f6d1ab2010368c384e02a`).
The expression sheet on this branch (`assignment-8/pitch/art/F4A1BDB6-…png`) is a different file and was not used.

**How.** Crop, Lanczos resize, then a green key: spill = g − max(r, b), opaque at spill ≤ 0.10, transparent at ≥ 0.30,
linear in between, and despill (g set to max(r, b) where spill > 0). Each output is fitted onto a transparent canvas,
centred and standing on the bottom edge.

```bash
# from fall-2026/zhefan-z/assignment-10/, sources first extracted with git show into <source-dir>
<godot> --headless --path walker-magic-zhefan --script res://tools/key_portraits.gd -- <source-dir>
```

Rerun in run 3 to check that it reproduces the committed outputs: all six SHA-256s identical.

**Not checked by a person:** the key's edges (the staff's green leaves may be partly keyed out). Zhefan checks them in
play.

**Where they are used.** Title screen: `witch_title`. Opening scene: `witch_curious`. Before the great wolf: `wolf_snarl`,
then `witch_determined`. After it falls: `wolf_calm`, then `witch_victorious`. End screen: `witch_victorious`.
The title screen's credits line labels them AI-generated (Gemini).
