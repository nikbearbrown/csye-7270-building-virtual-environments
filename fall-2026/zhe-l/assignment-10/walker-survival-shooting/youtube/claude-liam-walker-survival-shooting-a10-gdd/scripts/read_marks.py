#!/usr/bin/env python3
"""read_marks.py — scripts/marks.json from the take's input log (every 'mark' the driver wrote, with its frame).
Run: python -I scripts/read_marks.py <take>"""
import json
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
take = sys.argv[1]
log = Path(r"<film-work>/a10/gdd-logs") / take / "capture-loop-inputs.jsonl"
marks = {"_take": take}
for line in log.read_text(encoding="utf-8").splitlines():
    e = json.loads(line)
    if e.get("event") == "mark":
        marks[e["name"]] = e["frame"]
(REEL / "scripts" / "marks.json").write_text(json.dumps(marks, indent=1) + "\n", encoding="utf-8")
print(marks)
