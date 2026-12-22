#!/usr/bin/env python3
"""make_docs.py — document and terminal images for the boards, and the full-frame terminal for B13.

Terminal images: real output of the 2026-12-21 runs in the isolated copy of ea8df69b (evidence/tests/*.log), with the
command that produced it. Lines are selected, never edited. Export image: export-logs/ files at ea8df69b, verbatim lines.
Ledger image: TEST-REPORT.md section 10 at b7b10e38, rows abridged to their first clause (said on the image).
Stills: frames from the scripted-input take (gdd-captures/<take>), scaled.
Run: python -I scripts/make_docs.py
"""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
A10 = Path(r"<film-work>/a10")
EXP = A10 / "gdd-game" / "export-logs"
TESTS = REEL / "evidence" / "tests"
MONO = r"<brutalist.art>/runtime/fonts/PT_Mono/PTMono-Regular.ttf"
BOLD = r"<brutalist.art>/runtime/fonts/Lato/static/Lato-Bold.ttf"
REG = r"<brutalist.art>/runtime/fonts/Lato/static/Lato-Regular.ttf"
BG, FG, DIMC, HEAD, OK = (30, 27, 24), (242, 240, 233), (150, 146, 138), (58, 53, 48), (190, 214, 176)
OUT = REEL / "docs"
OUT.mkdir(exist_ok=True)


def wrap(s, n):
    out = []
    while len(s) > n:
        k = s.rfind(" ", 0, n)
        k = n if k < n // 2 else k
        out.append(s[:k])
        s = "    " + s[k:].lstrip()
    out.append(s)
    return out


def term(name, w, h, title, cmd, rows, size, ext="jpg", cols=1):
    im = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(im)
    hh = int(size * 2.0)
    d.rectangle([0, 0, w, hh], fill=HEAD)
    d.text((int(size * 1.2), int(size * 0.45)), title, font=ImageFont.truetype(MONO, int(size * 0.9)), fill=FG)
    f = ImageFont.truetype(MONO, size)
    lh = int(size * 1.3)
    n = int((w / cols - size * 2.4) / (size * 0.6))
    lines = [("$ " + c, DIMC) for c in cmd] + ([("", FG)] if cmd else [])
    for r in rows:
        col = OK if r.lstrip().startswith("PASS") or "PASS, 0 FAIL" in r or "ALL PASS" in r else FG
        lines += [(p, col) for p in wrap(r, n)]
    per = (h - hh - size) // lh
    for i, (t, col) in enumerate(lines):
        c, k = divmod(i, per)
        if c >= cols:
            raise SystemExit(f"{name}: {len(lines)} lines do not fit in {cols} x {per}")
        d.text((int(size * 1.2) + c * w // cols, hh + size // 2 + k * lh), t, font=f, fill=col)
    p = OUT / f"{name}.{ext}"
    im.save(p, quality=92) if ext == "jpg" else im.save(p)
    return len(lines)


# ── B11 board: the audit ──────────────────────────────────────────────────────
aud = (TESTS / "godot_test_drone_audit_60fps.log").read_text(encoding="utf-8").splitlines()


def short(l):
    return (l.replace("suspicion-zone exposure", "exposure").replace(", discovery-zone exposure 1.000", "")
            .replace("drone camera (-5.0, 0.276073, 59.19856), player character (-5.0, -1.499002, 65.62837), ", ""))


pick = [aud[2], short(aud[4]), aud[5], aud[6], short(aud[7]), aud[10], aud[11], aud[12], aud[-1] if "PASS," in aud[-1] else
        next(l for l in aud if "PASS, 0 FAIL" in l)]
term("term_audit", 2000, 760, "test_drone_audit.gd · isolated copy of ea8df69b · 2026-12-21",
     ["./scripts/run-test.sh test_drone_audit.gd 60"], pick, 34)

# ── B23 board: export evidence ────────────────────────────────────────────────
sha = (EXP / "sha256.txt").read_text(encoding="utf-8").splitlines()
head = (EXP / "pack_listing.tsv").read_text(encoding="utf-8").splitlines()[0]
tests_in = sum(1 for l in (EXP / "pack_listing.tsv").read_text(encoding="utf-8").splitlines()[1:] if "tests/" in l)
nscenes = len((EXP / "scene_node_counts_pack.tsv").read_text(encoding="utf-8").splitlines())
same = (EXP / "scene_node_counts_pack.tsv").read_bytes() == (EXP / "scene_node_counts_project.tsv").read_bytes()
errs = sum(1 for l in (EXP / "run_exported.log").read_text(encoding="utf-8").splitlines() if "ERROR" in l)
rows = ["sha256.txt:"] + [f"  {s[:16]}…  {s.split('*')[1]}" for s in sha[:2]] + [
    "pack_listing.tsv, line 1:", "  " + head,
    "pack_listing.tsv, paths under tests/:", f"  {tests_in}",
    "scene_node_counts_project.tsv vs scene_node_counts_pack.tsv:",
    f"  {'byte-identical' if same else 'DIFFERENT'} ({nscenes} scenes)",
    "run_exported.log, lines with ERROR:", f"  {errs}"]
assert same and tests_in == 0 and errs == 0
term("term_export", 2000, 760, "export-logs/ at ea8df69b · read by make_docs.py (no shell)", [], rows, 34)

# ── B13 full frame: the save test ─────────────────────────────────────────────
sav = (TESTS / "godot_test_save_files_60fps.log").read_text(encoding="utf-8").splitlines()
keep = [l for l in sav if l.startswith("==") or l.lstrip().startswith("PASS")]
cjk = sum(1 for l in sav if any(ord(c) > 0x2e80 for c in l))
term("term_save", 3840, 2010, f"test_save_files.gd · isolated copy of ea8df69b · 2026-12-21 · headers and PASS lines ({len(keep)} of {len(sav)})",
     ["./scripts/run-test.sh test_save_files.gd 60"], keep, 29, ext="png", cols=2)

# ── B24 figure: the pitch ledger ──────────────────────────────────────────────
rep = (REEL / "sources" / "TEST-REPORT.md").read_text(encoding="utf-8").splitlines()
i = next(k for k, l in enumerate(rep) if l.startswith("## 10."))
tab = [l for l in rep[i:i + 12] if l.startswith("| ") and not l.startswith("| What") and not l.startswith("|---")]
W, H = 3400, 1300
im = Image.new("RGB", (W, H), (255, 253, 248))
d = ImageDraw.Draw(im)
fb, fr, fh = ImageFont.truetype(BOLD, 54), ImageFont.truetype(REG, 50), ImageFont.truetype(BOLD, 44)
d.text((40, 20), "WHAT ASSIGNMENT 8 SAID \u201cWILL BE THERE\u201d", font=fh, fill=(102, 85, 70))
d.text((1900, 20), "RESULT (TEST-REPORT §10)", font=fh, fill=(102, 85, 70))
y = 100
for row in tab:
    cells = [c.strip() for c in row.strip("|").split("|")]
    said = cells[0].split(":")[0].split(" (")[0].split(";")[0]
    res = cells[1].replace("**", "")
    for cut in (", used", "; on 2026", "; you cannot", " (export"):
        res = res.split(cut)[0]
    d.line([(40, y), (W - 40, y)], fill=(204, 198, 186), width=3)
    yy = y + 28
    for part in wrap(said, 52):
        d.text((40, yy), part.strip(), font=fr, fill=(52, 45, 36)); yy += 64
    y2 = y + 28
    for part in wrap(res, 46):
        d.text((1900, y2), part.strip(), font=fb, fill=(102, 55, 37)); y2 += 64
    y = max(yy, y2) + 22
d.text((40, H - 70), "Rows abridged (cut at the first clause, words unchanged); full rows and evidence in TEST-REPORT.md §10 (course repo b7b10e38).",
       font=ImageFont.truetype(REG, 38), fill=(86, 71, 57))
assert y < H - 80, y
im.save(OUT / "doc_ledger.jpg", quality=92)

# ── stills from the scripted-input take ───────────────────────────────────────
marks = json.load(open(REEL / "scripts" / "marks.json", encoding="utf-8")) if (REEL / "scripts" / "marks.json").exists() else {}
take = marks.get("_take")
for name, key, off in [("still_title", "title", 60), ("still_stand", "start_pressed", 30), ("still_raid", "f3", 171)]:
    if take and key in marks:
        src = A10 / "gdd-captures" / take / f"frame{marks[key] + off:08d}.png"
        im = Image.open(src).convert("RGB")
        im.resize((1920, 1080), Image.LANCZOS).save(OUT / f"{name}.jpg", quality=90)
        if name == "still_title":  # the seat on the steps, without the menu text at the left
            im.crop((1100, 300, 3840, 2160)).resize((1370, 930), Image.LANCZOS).save(OUT / "still_title_crop.jpg", quality=90)
print("save log: kept", len(keep), "of", len(sav), "lines;", cjk, "lines with CJK omitted")
