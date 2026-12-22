"""Write PROMPTS.md for a reel (agent): the production prompt verbatim, the mid-run addition, and the prompts shown on screen."""
import json, sys
from pathlib import Path
reel = Path(sys.argv[1]); film = sys.argv[2]
sheet = json.loads((reel / "beat_sheet.json").read_text(encoding="utf-8"))
title = sheet["metadata"]["title"]
prompt = Path("C:/Users/lenovo/Downloads/prompt-7.txt").read_text(encoding="utf-8").rstrip()
shown = []
for b in sheet["beats"]:
    r = b["shot"].get("remotion") or {}
    if r.get("pattern") == "ClaudeComposerAsk":
        p = r["props"]
        shown.append(f"### {b['beat_id']} ({b['act']}): greeting \"{p['greeting']}\"\n\n```\n{p['command']}\n```\n\n"
                     f"Output lines on the card: " + "; ".join(f"\"{o}\"" for o in p.get("output", [])) + "\n\n"
                     f"Role: {b['role_note']}\n")
out = f"""# PROMPTS — {title}

The prompts that made this film, and the prompts shown in it. Agent-written record (Claude Code), 2026-12-12, run 7.

## The production prompt (Zhefan's prompt-7, verbatim)

This film is {film} of Part B. The whole prompt is quoted, unchanged.

```
{prompt}
```

## The mid-run addition (Zhefan's message during run 7)

Zhefan's words, verbatim (English as given, then the Chinese original):

> "If you hide behind the rock and wait for the cooldowns, the best time gets longer. To get a good time you have to
> combine the skills (dash, interrupt, reading the armour), not just hide."
>
> "如果躲在石头后面反复刷技能cd，best击败就会变长，所以想要优秀成绩必须要灵活使用技能组合，不能直接躲着"

The message asked for these words in `PLAYTEST-2026-12-12.md`, in `GDD.md` and in the GDD film, where the rock and the
save rules meet, as Zhefan's observation from play with the audit evidence, and said: "Do not change the game for it."
(The rest of the message is summarised here, not quoted.) Done in commit `57df00642` (PLAYTEST, GDD A10.8b) and in the
GDD film's B22.

## Prompts shown on screen

Both are Walker composer cards drawn by the toolkit's `ClaudeComposerAsk`. The opening card is an **illustrative
reconstruction**, labelled so on screen and in the narration, not a transcript of a real session: the real input was
Zhefan's change brief, its revisions and `GDD.md`. The Your Turn card is a prompt offered to the viewer.

""" + "\n".join(shown)
if len(sys.argv) > 3:  # a later correction prompt for this film, quoted verbatim
    extra = Path(sys.argv[3]).read_text(encoding="utf-8").rstrip()
    out += f"""
## The Verdict correction (Zhefan's prompt, 2026-12-14, verbatim)

Before it, Zhefan asked for a read-only check of a reviewer's finding (Gemini, reading film 2): that the Verdict
expanded the capacity tags wrongly. Claude Code confirmed four wrong names, changing nothing (summarised here, not
quoted). Then:

```
{extra}
```
"""
(reel / "PROMPTS.md").write_text(out, encoding="utf-8")
print("ok", len(shown))
