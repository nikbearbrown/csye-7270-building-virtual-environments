# TYPECHECK.md — GATE T

Reel: `claude-liam-walker-survival-shooting-a10-walkthrough`  |  Checked: 2026-12-21T17:47  |  Overall: PASS  |  Beats checked: 27  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | bookend | light | min-size §8.1: min text-run height 236px >= floor 41px | PASS | — |
| B02 | media | — | no video | SKIP | — |
| B03 | media | — | no video | SKIP | — |
| B04 | media | — | no video | SKIP | — |
| B05 | media | — | no video | SKIP | — |
| B06 | media | — | no video | SKIP | — |
| B07 | media | — | no video | SKIP | — |
| B08 | media | — | no video | SKIP | — |
| B09 | media | — | no video | SKIP | — |
| B10 | media | — | no video | SKIP | — |
| B11 | media | — | no video | SKIP | — |
| B12 | media | — | no video | SKIP | — |
| B13 | media | — | no video | SKIP | — |
| B14 | media | — | no video | SKIP | — |
| B15 | media | — | no video | SKIP | — |
| B16 | media | — | no video | SKIP | — |
| B17 | media | — | no video | SKIP | — |
| B18 | media | — | no video | SKIP | — |
| B19 | media | — | no video | SKIP | — |
| B20 | media | — | no video | SKIP | — |
| B21 | media | — | no video | SKIP | — |
| B22 | media | — | no video | SKIP | — |
| B23 | media | — | no video | SKIP | — |
| BVDT | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| BTURN | bookend | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| BOUT | bookend | light | min-size §8.1: min text-run height 49px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 0 | 0 |
| min-size §8.1 | 5 | 0 |
| overflow §8.2 | 5 | 0 |
| contrast §8.3 | 5 | 0 |
| contrast-local §8.3b | 5 | 0 |
| bbox-overlap §8.6b | 5 | 0 |
| card-clip §8.13 | 5 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
