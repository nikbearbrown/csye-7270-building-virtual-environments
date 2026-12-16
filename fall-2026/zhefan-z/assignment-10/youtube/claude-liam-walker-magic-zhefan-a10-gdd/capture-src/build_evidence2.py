#!/usr/bin/env python3
"""Film 2 (agent): copy small evidence files into the reel's evidence/ and write gdd-evidence.json (godot-gdd contract)."""
import hashlib, json, shutil, subprocess, sys
from pathlib import Path

A = Path("E:/7270/csye-7270-course/fall-2026/zhefan-z/assignment-10")
REEL = A / "youtube/claude-liam-walker-magic-zhefan-a10-gdd"
W = A / "youtube/claude-liam-walker-magic-zhefan-a10-walkthrough"
EV = REEL / "evidence"
EV.mkdir(exist_ok=True)


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


ITEMS = []


def copy(src, name, method, supports):
    dst = EV / name
    shutil.copyfile(src, dst)
    ITEMS.append({"path": f"evidence/{name}", "sha256": sha(dst), "source": str(Path(src).relative_to(A)).replace("\\", "/"),
                  "method": method, "supports": supports})


def lines(src, a, b, name, method, supports):
    dst = EV / name
    txt = Path(src).read_text(encoding="utf-8").splitlines()[a - 1:b]
    dst.write_text(f"# {Path(src).relative_to(A).as_posix()} lines {a}-{b}, copied verbatim (agent)\n" + "\n".join(txt) + "\n",
                   encoding="utf-8")
    ITEMS.append({"path": f"evidence/{name}", "sha256": sha(dst), "source": f"{Path(src).relative_to(A).as_posix()}:{a}-{b}",
                  "method": method, "supports": supports})


L = A / "logs"
copy(L / "a10-run2/after-persistence/walker-magic-zhefan_audit_hide_after_hit_60fps.log", "audit_hide_after_hit_run2_a9-code_60fps.log",
     "scripted audit (input only), A9 code, run 2", "B11: the prediction did not hold: TELEGRAPH@96 from 143 px after the hit; prediction_held false")
copy(L / "a10-run3/audit_hide_after_hit_rock-stops-wolf_60fps.log", "audit_hide_after_hit_run3_after-fix_60fps.log",
     "scripted audit rerun after fc0919d74, run 3", "B11: after the fix, CHASE@36 x180 then PATROL@216; no wind-up")
for r in (30, 60, 144):
    copy(L / f"a10-run5/after-hiding-rewrites/walker-magic-zhefan_audit_hide_and_shoot_{r}fps.log", f"audit_hide_and_shoot_run5_{r}fps.log",
         f"scripted audit (input only), 900 ticks, {r} fps, run 5",
         "B22: hiding never wins (22 casts, wolf HP 10); open-floor clicker wolf HP 2, player HP 1 at 60")
lines(A / "HANDOFF.md", 1326, 1356, "handoff_run5_fight_ticks.txt", "HANDOFF.md excerpt (run 5, test results recorded from logs)",
      "B22: the input-only fights: fast 451 -> 631 (10.52 s), slow 498 -> 775 (12.92 s) after revision 5")
copy(W / "capture-src/session-result.txt", "film1_session-result.txt", "capture driver's own judgement of film 1's session take",
     "B22: the scripted skill route's DEAD tick, 608 ticks (10.13 s), saved to the scratch folder")
S = L / "a10-run7/start"
copy(S / "SUMMARY.txt", "run7_start_SUMMARY.txt", "scripts/run-all.sh at the start of run 7 (APPDATA scratch)",
     "B04, B07, B09, B11, B13, B16, B21: per-suite check counts, 0 failures; real user:// 96 files byte-identical")
copy(S / "real-userdir-before.txt", "run7_real-userdir-before.txt", "sha256 list of the real save folder before the run (read only)",
     "B21: the real save folder before")
copy(S / "real-userdir-after.txt", "run7_real-userdir-after.txt", "sha256 list of the real save folder after the run (read only)",
     "B21: the real save folder after, identical")
for t in ("roundtrip", "missing", "corrupt", "newer", "unwritable", "pause_time", "isolation"):
    copy(S / f"walker-magic-zhefan_test_save_{t}_60fps.log", f"test_save_{t}_60fps.log", "committed test, input only, 60 fps, run 7 start",
         f"B21: save rule case '{t}'")
for t in ("boss_rules", "boss_rock_sight", "dash", "story_scenes", "session"):
    copy(S / f"walker-magic-zhefan_test_{t}_60fps.log", f"test_{t}_60fps.log", "committed test, 60 fps, run 7 start",
         {"boss_rules": "B04, B09: R1-R8 incl. R2 45-tick wind-up", "boss_rock_sight": "B11: no wind-up while hidden",
          "dash": "B07: the dash numbers", "story_scenes": "B13: three scenes, skippable",
          "session": "B03: title to end screen by input"}[t])
E = L / "a10-run6/export"
copy(E / "pack_3_listing.txt", "export_pack_3_listing.txt", "pack listing (tools), run 6", "B23: 237 files, no tests/, teach/, youtube/, logs/, .md")
copy(E / "export_release.log", "export_release.log", "--export-release log, run 6", "B23: release export, exit 0")
copy(A / "PLAYTEST-2026-12-12.md", "PLAYTEST-2026-12-12.md", "Zhefan's playtest record (recorded by claude.ai from Zhefan's words; committed 57df00642)",
     "B03, B09, B22, B23, B25: the exe played, 'feels good', 'it reacted as I expected', the hide-and-cooldown words")
lines(A / "TEST-REPORT.md", 236, 262, "test-report_export_section.txt", "TEST-REPORT.md export section excerpt",
      "B23: pack verdicts and release SHA-256 82ad37c2...afeb3")
lines(A / "PERFORMANCE.md", 12, 37, "performance_frame_time.txt", "PERFORMANCE.md table excerpt (measured at 640x360)",
      "B24: boss room 0.692 ms with the backdrop vs 0.345 ms without")
lines(A / "TEST-REPORT.md", 25, 36, "test-report_evening_update.txt", "TEST-REPORT.md excerpt (the evening update, supersedes 'pending')",
      "B23: export-ready, verified by a person (Zhefan's play of the release exe)")
lines(A / "FRICTIONAL.md", 121, 140, "frictional_five_capacities.txt", "FRICTIONAL.md excerpt (Zhefan's record)",
      "B27: the five capacities, each moment and commit")
git = subprocess.run(["git", "-C", str(A), "show", "-s", "--format=%H %ad %s", "--date=short", "f305e33d1", "91e99346e",
                      "72d0cfe97", "9e53dad52", "2d2c74246", "3e434ba75", "e868a4379", "4938d3b79", "bfa1a413e", "99576a30e",
                      "8ee902143", "b0ebc6eb9", "7fb24ffc5", "fc0919d74", "e89ff9546", "8a47dbc89", "57df00642",
                      "3e549b025", "85b5972e2"],
                     capture_output=True, text=True, encoding="utf-8", check=True).stdout
(EV / "commits.txt").write_text("# git show -s for the commits this film names (agent)\n" + git, encoding="utf-8")
ITEMS.append({"path": "evidence/commits.txt", "sha256": sha(EV / "commits.txt"), "source": "git show -s",
              "method": "git log metadata", "supports": "B11, B20, B23, B27: commit ids, dates and order (3e434ba75 before e868a4379)"})
for t in ("session", "chase"):
    c = REEL / "capture" / f"{t}.mp4"
    ITEMS.append({"path": f"capture/{t}.mp4", "sha256": sha(c), "source": f"film 1 capture/{t}.mp4 (same bytes)",
                  "method": "scripted-input Movie Maker capture, rev 57df00642, APPDATA scratch (film 1 CAPTURE.md)",
                  "supports": {"session": "B08, B15: interrupt, dash, the backdrop", "chase": "B10: sight chase, hit chase, no attack unseen"}[t]})

gdd = A / "GDD.md"
ex = json.loads((REEL / "capture-src/excerpts.json").read_text(encoding="utf-8"))
SEC = {
    "Vision (the game in brief)": ["B03"], "1. Design pillars": ["B04"], "2. Core gameplay loop": ["B05"],
    "3. Player experience goals": ["B06"], "4. Core mechanics": ["B07", "B08"], "5. Systems": ["B09", "B10", "B11"],
    "6. Progression": ["B12"], "7. World and environment": ["B12"], "8. Narrative": ["B13"], "9. Characters": ["B13"],
    "10. Art direction": ["B14", "B15"], "11. Sound and music": ["B16"], "12. Feature list": ["B17", "B18", "B19"],
    "13. Out of scope": ["B20"], "14. Technical requirements": ["B23"], "15. Risks": ["B24"], "16. Open questions": ["B25"],
    "Assignment 10 update (2026-12-12): what exists now": ["B02", "B11", "B21", "B22"],
}
ledger = {"schema_version": 1,
          "document": {"path": "../../GDD.md", "sha256": sha(gdd), "version": "2.0 (2026-11-21) + Assignment 10 update",
                       "commit": "57df00642"},
          "game": {"revision": "57df00642", "build_id": "f7f69e504543aad6f51caad64c80d045bed8267965a65347f1d4ab2149167492"},
          "sections": [{"heading": h, "beat_ids": ids} for h, ids in SEC.items()],
          "excerpts": ex, "evidence": ITEMS,
          "note": "Agent-written (Claude Code), run 7. Structural record for verify_gdd.py; editorial accuracy and human judgement "
                  "are separate (FACTCHECK.md)."}
(REEL / "gdd-evidence.json").write_text(json.dumps(ledger, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
print(len(ITEMS), "evidence items;", len(ex), "excerpts;", len(SEC), "sections")
