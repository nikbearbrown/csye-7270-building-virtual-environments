# TYPECHECK.md — GATE T

Reel: `claude-liam-walker-survival-shooting-a10-gdd`  |  Checked: 2026-12-21T16:51  |  Overall: PASS  |  Beats checked: 30  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | bookend | light | min-size §8.1: min text-run height 217px >= floor 41px | PASS | — |
| B02 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B03 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B04 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B05 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B06 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B07 | media | — | no video | SKIP | — |
| B08 | media | — | no video | SKIP | — |
| B09 | media | — | no video | SKIP | — |
| B10 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B11 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B12 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B13 | media | — | no video | SKIP | — |
| B14 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B15 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B16 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B17 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B18 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B19 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B20 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B22 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B23 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B24 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B25 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B26 | remotion | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| BVDT | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BHTF | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| BOUT | bookend | dark | min-size §8.1: min text-run height 49px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 21 | 0 |
| min-size §8.1 | 26 | 0 |
| overflow §8.2 | 26 | 0 |
| contrast §8.3 | 26 | 0 |
| contrast-local §8.3b | 26 | 0 |
| bbox-overlap §8.6b | 26 | 0 |
| card-clip §8.13 | 26 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
