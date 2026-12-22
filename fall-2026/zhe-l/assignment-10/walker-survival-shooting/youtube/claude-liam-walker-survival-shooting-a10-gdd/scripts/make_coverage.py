#!/usr/bin/env python3
"""make_coverage.py — gdd-evidence.json (the ledger ./art godot-gdd --check reads) and GDD-COVERAGE.md.

Sections: every '## ' heading of sources/GDD.md (b7b10e38), each mapped to the beats that narrate it.
Excerpts: scripts/excerpts.json written by make_sheet.py (exact lines, by number).
Evidence: files inside the reel, hashed now.
Run after make_sheet.py: python -I scripts/make_coverage.py
"""
import hashlib
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
GDD = REEL / "sources" / "GDD.md"


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


lines = GDD.read_text(encoding="utf-8").splitlines()
heads = [l[3:].strip() for l in lines if l.startswith("## ")]
sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))
beats = {b["beat_id"]: b for b in sheet["beats"]}
cover = {}
for b in sheet["beats"]:
    for h in b.get("gdd_sections", []):
        cover.setdefault(h, []).append(b["beat_id"])
extra = {"6. Mechanics": ["B11", "B20"], "12. Feature list (one label per feature)": ["B10", "B12", "B14", "B23"],
         "4. Core loop": ["B07", "B08", "B09"], "9. World": ["B08"]}
for h, ids in extra.items():
    cover.setdefault(h, [])
    cover[h] += [i for i in ids if i not in cover[h]]
unknown = set(cover) - set(heads)
assert not unknown, unknown
missing = [h for h in heads if h not in cover]
assert not missing, missing
sections = [{"heading": h, "beat_ids": cover[h]} for h in heads]
excerpts = json.loads((REEL / "scripts" / "excerpts.json").read_text(encoding="utf-8"))

EVID = [
    ("sources/GDD.md", "git show b7b10e38:fall-2026/zhe-l/assignment-10/walker-survival-shooting/GDD.md", "The design document the film walks; every board excerpt is an exact line of it."),
    ("sources/TEST-REPORT.md", "git show b7b10e38 (same folder)", "Export state, saves, menu, pitch ledger (§10), human checks, known limitations."),
    ("sources/CHANGE-BRIEF.md", "git show b7b10e38 (same folder)", "Save rules and drone test contract written before the code (d8e86e95 first version)."),
    ("sources/FRICTIONAL.md", "git show b7b10e38:fall-2026/zhe-l/assignment-10/FRICTIONAL.md", "Zhe Liu's Five Supervisory Capacities text quoted in the verdict."),
    ("sources/SOURCES.md", "git show b7b10e38 (same folder)", "Who did what: Claude Code code, Codex walk/run animation."),
    ("sources/README.md", "git show b7b10e38 (same folder)", "Pitch ledger summary and submission description."),
    ("sources/A8-PROJECT-BRIEF.md", "git show b7b10e38:fall-2026/zhe-l/assignment-8/pitch/PROJECT-BRIEF.md", "The Assignment 8 'will exist' list."),
    ("evidence/tests/godot_test_drone_audit_60fps.log", "./scripts/run-test.sh test_drone_audit.gd 60 in the isolated copy of ea8df69b, 2026-12-21", "Audit: panel open, 6.53 m, exposure 1.000, discovered; 14 PASS."),
    ("evidence/tests/godot_test_save_files_60fps.log", "./scripts/run-test.sh test_save_files.gd 60 in the isolated copy, 2026-12-21", "Save rules: version first, .corrupt, newer never overwritten, temp then rename; 83 passed."),
    ("evidence/tests/godot_test_drone_brain_60fps.log", "./scripts/run-test.sh test_drone_brain.gd 60 in the isolated copy, 2026-12-21", "Drone state machine: 51 PASS."),
    ("evidence/export-logs/sha256.txt", "copied from ea8df69b export-logs/", "SHA-256 of the English-copy exe, pck and zip."),
    ("evidence/export-logs/pack_listing.tsv", "copied from ea8df69b export-logs/", "482 files in the pack, none under tests/."),
    ("evidence/export-logs/scene_node_counts_pack.tsv", "copied from ea8df69b export-logs/", "37 scene node counts in the pack."),
    ("evidence/export-logs/scene_node_counts_project.tsv", "copied from ea8df69b export-logs/", "37 scene node counts in the project, byte-identical to the pack."),
    ("evidence/export-logs/run_exported.log", "copied from ea8df69b export-logs/", "Exported build run: 0 ERROR lines."),
    ("capture/capture-loop.tsv", "Movie Maker take 'loop', scripted input, isolated copy of ea8df69b", "Per-frame log of the gameplay shown in B07–B09 (positions, steps, drone state, keys)."),
    ("capture/capture-loop-inputs.jsonl", "Same take", "Every synthetic input event sent by the driver."),
    ("capture/loop.mp4", "Encoded from the take's PNG frames, unretimed", "The gameplay footage itself."),
    ("docs/term_audit.jpg", "make_docs.py from evidence/tests/godot_test_drone_audit_60fps.log", "Board image for B11."),
    ("docs/term_export.jpg", "make_docs.py from evidence/export-logs/", "Board image for B23."),
    ("docs/term_save.png", "make_docs.py from evidence/tests/godot_test_save_files_60fps.log", "Full frame for B13."),
    ("docs/doc_ledger.jpg", "make_docs.py from sources/TEST-REPORT.md §10", "Figure for B24."),
]
evidence = []
for rel, method, supports in EVID:
    p = REEL / rel
    if p.is_file():
        evidence.append({"path": rel, "sha256": sha(p), "method": method, "supports": supports})
    else:
        print("missing evidence:", rel)
ledger = {"schema_version": 1,
          "document": {"path": "sources/GDD.md", "sha256": sha(GDD), "revision": "b7b10e38",
                       "origin": "fall-2026/zhe-l/assignment-10/walker-survival-shooting/GDD.md"},
          "game": {"revision": "ea8df69b296af3af58b06f71d1698895af126a50"},
          "sections": sections, "excerpts": excerpts, "evidence": evidence}
(REEL / "gdd-evidence.json").write_text(json.dumps(ledger, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

md = ["# GDD-COVERAGE — claude-liam-walker-survival-shooting-a10-gdd", "",
      f"Document: `GDD.md` at course-repo commit b7b10e38 (SHA-256 `{sha(GDD)}`). Game: ea8df69b.",
      "Every `## ` section is narrated; none is excluded. Status words follow the GDD's own four labels; the film's",
      "design_status per beat is one of proposed / implemented / observed / pending / comparison.", "",
      "| GDD section | Beats | Beat status |", "|---|---|---|"]
for s in sections:
    st = ", ".join(f"{i}: {beats[i].get('design_status', '-')}" for i in s["beat_ids"])
    md.append(f"| {s['heading'].replace('|', '/')} | {', '.join(s['beat_ids'])} | {st} |")
md += ["", "## Exact excerpts", "", "| Beat | GDD line | Excerpt (start) |", "|---|---|---|"]
for e in excerpts:
    md.append(f"| {e['beat_id']} | {e['start_line']} | {e['text'][:90].replace('|', '/')}… |")
md += ["", "## Kept apart", "",
       "- **Tested** (GDD label): an automated test names it; shown with the test's real output where the film says so (B11, B13).",
       "- **Implemented**: in the game, checked by hand or screenshot; the film shows it in scripted-input footage, which is not a playtest.",
       "- **Proposed**: written, not built (progression, tasks, trade, story) — B05, B06, B18.",
       "- **Human decision pending**: four gates, experience goals, death, 40 open questions — B03, B19, B25. The film does not answer them.",
       "- **Observed in this film**: what the scripted take and the 2026-12-21 test runs showed (B07–B09, B11, B13, B23).", ""]
(REEL / "GDD-COVERAGE.md").write_text("\n".join(md), encoding="utf-8")
print(len(sections), "sections,", len(excerpts), "excerpts,", len(evidence), "evidence files")
