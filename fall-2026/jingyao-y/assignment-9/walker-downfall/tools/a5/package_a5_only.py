"""Build an A5-only submission with an exact Markdown allowlist."""
from pathlib import Path
import hashlib
import json
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[2]
REPO = ROOT.parent / "csye-7270-course"
PREFIX = "fall-2026/jingyao-y/assignment-5/walker-downfall/"
SOURCE = REPO / PREFIX
OUTPUT = ROOT.parent / "canvas-submission/assignment-5"
ZIP = OUTPUT / "walker-downfall-a5-only.zip"
DOCS = {
    "CHANGE-BRIEF.md", "CLAUDE.md", "LANGUAGE-NOTES.md", "MATERIALS.md",
    "TEST-REPORT.md", "FRICTIONAL.md", "SOURCES.md", "README.md", "SUBMISSION.md",
}
MEDIA = {".mp4", ".mp3", ".avi", ".mov", ".webm", ".wav", ".ogg", ".m4a", ".aac"}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    commit = subprocess.check_output(
        ["git", "rev-parse", "a5^{commit}"], cwd=REPO, text=True
    ).strip()
    selected = {}
    omitted = []

    def add(path):
        path = Path(path)
        name = path.as_posix()
        full = SOURCE / path
        if not full.is_file():
            return
        reason = None
        if full.suffix.lower() == ".md" and name not in DOCS:
            reason = "Markdown outside the nine required documents"
        elif any(part in (".godot", ".git", "__pycache__", "node_modules") for part in path.parts):
            reason = "Generated cache"
        elif full.suffix.lower() in MEDIA:
            reason = "Audio/video excluded by request"
        elif name == "a5/sessions/session-2b.jsonl":
            reason = "Oversized raw session; annotated excerpt supplied"
        elif name == "evidence/a5/delivery-manifest.json":
            reason = "Whole-project inventory replaced by this package inventory"
        elif name.startswith("evidence/a5/step4/language-notes-"):
            reason = "Superseded document draft"
        elif name in ("evidence/a5/step4/records-manifest.json",):
            reason = "Historical inventory refers to omitted document drafts"
        if reason:
            omitted.append({"path": name, "reason": reason})
        else:
            selected[name] = full.read_bytes()

    for name in DOCS:
        assert (SOURCE / name).is_file(), name
        add(name)

    # A5 code before the complete-project asset copy: no unrelated game modules.
    changed = subprocess.check_output(
        ["git", "diff", "--name-only", "45e2893b^", "aa4d5cb1", "--", PREFIX],
        cwd=REPO, text=True,
    ).splitlines()
    for entry in changed:
        name = entry.removeprefix(PREFIX)
        if name.startswith(("entities/", "world/", "tests/", "materials/", "shaders/", "scripts/", "textures/")):
            add(name)

    for folder in (
        "shaders", "materials", "textures/cargo_panel", "textures/hint_experiment",
        "a5/prompts", "a5/sessions", "evidence/a5", "logs/baseline", "tools/a5",
    ):
        for full in (SOURCE / folder).rglob("*"):
            if full.is_file():
                add(full.relative_to(SOURCE))
    add("a5/ground_hazard.diff")
    for pattern in ("a5_*.log", "test_fire_shader*fps.log", "test_materials*fps.log", "normal_map_check*fps.log"):
        for full in (SOURCE / "logs").glob(pattern):
            # Engine capture/import/probe logs, not publishing or film-build output.
            if pattern == "a5_*.log" and not full.name.startswith(("a5_capture_", "a5_import_", "a5_reimport_", "a5_probe_", "a5_make_")):
                continue
            add(full.relative_to(SOURCE))

    # Avoid including the obsolete full-project packager in this reduced package.
    selected.pop("tools/a5/package_canvas.py", None)
    selected["tools/a5/package_a5_only.py"] = Path(__file__).read_bytes()

    source_link = "https://github.com/nikbearbrown/csye-7270-building-virtual-environments/tree/a5/" + PREFIX
    selected["SUBMISSION.md"] = f"""# Assignment 5 — A5-only submission

This archive contains the Assignment 5 changes and evidence only. It is not a
standalone copy of the full game. Preserve the included paths when applying the
files to the [complete course project]({source_link}).

Source: tag `a5`, commit `{commit}`. The original project and tag are unchanged.

Included: the four shaders; the fire driver and hazard integration; cargo
materials and textures; A5 scenes, tests and capture helpers; the unchanged test
wrapper and baseline logs; prompts, session records and the oversized session
excerpt; mutation, pixel, import and regression evidence.

The only Markdown files are CHANGE-BRIEF, CLAUDE, LANGUAGE-NOTES, MATERIALS,
TEST-REPORT, FRICTIONAL, SOURCES, README and this SUBMISSION note. Duplicate
write-ups, guides, earlier document drafts and film-production Markdown are
omitted. Texture provenance remains documented in SOURCES and MATERIALS.

Unrelated game resources, .godot caches, recordings, the film and audio files are
excluded. PNGs required for the material and screenshot evidence are included.

The recorded fresh-checkout result is 72/73 original suites (test_item_icons
remains), fire 89/89 at 30/60/144 fps, materials 120/120 and normal-map exit 0.
This packaging step does not rerun or change those tests.

A5-PACKAGE-MANIFEST.json lists the included files and their SHA-256 hashes. The
older inventories retained inside evidence describe their original experiments,
not additional files promised by this reduced archive.
""".encode("utf-8")

    assert {name for name in selected if name.lower().endswith(".md")} == DOCS
    assert "project.godot" not in selected
    assert not any(Path(name).suffix.lower() in MEDIA for name in selected)
    rows = [{"path": name, "bytes": len(data), "sha256": sha(data)} for name, data in sorted(selected.items())]
    manifest = {
        "scope": "Assignment 5 changes and evidence; requires the complete course project",
        "source_commit": commit, "source_tag": "a5", "required_markdown": sorted(DOCS),
        "file_count_excluding_manifest": len(rows), "total_bytes_excluding_manifest": sum(r["bytes"] for r in rows),
        "files": rows, "omitted_within_selected_folders": sorted(omitted, key=lambda row: row["path"]),
    }
    selected["A5-PACKAGE-MANIFEST.json"] = (json.dumps(manifest, indent=2) + "\n").encode("utf-8")
    with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED, compresslevel=6, allowZip64=True) as archive:
        for name, data in sorted(selected.items()):
            archive.writestr("walker-downfall-a5/" + name, data)
    with zipfile.ZipFile(ZIP) as archive:
        assert archive.testzip() is None
        assert len(archive.namelist()) == len(selected)
        for row in rows:
            assert sha(archive.read("walker-downfall-a5/" + row["path"])) == row["sha256"]
        md = sorted(name.removeprefix("walker-downfall-a5/") for name in archive.namelist() if name.lower().endswith(".md"))
        assert md == sorted(DOCS)
    report = {"zip": str(ZIP), "bytes": ZIP.stat().st_size, "sha256": sha(ZIP.read_bytes()),
              "entries": len(selected), "markdown": md, "crc_check": "PASS", "file_hash_check": "PASS",
              "scope": "A5 only", "standalone_game": False, "exported_media_included": False}
    (OUTPUT / "a5-only-verification.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
