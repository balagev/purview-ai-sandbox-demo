#!/usr/bin/env python3
"""Hide or show walkthrough screenshots that don't exist yet.

Run from the repository root:
    python tools/walkthrough-images.py

Image lines in docs/walkthrough/*.md whose file is missing are turned into an HTML comment
(together with their caption line), so GitHub shows no broken image. When the file is added
later, running the script again restores the image and its caption.
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent / "docs" / "walkthrough"
IMG = re.compile(r"^!\[(?P<alt>[^\]]*)\]\((?P<src>images/[^)]+)\)$")
PENDING = re.compile(r"^<!-- pending-screenshot (?P<src>images/\S+) \| (?P<alt>.*?) \| (?P<cap>.*?) -->$")

for md in sorted(ROOT.glob("*.md")):
    lines = md.read_text(encoding="utf-8").split("\n")
    out, i, changed = [], 0, False
    while i < len(lines):
        line = lines[i]
        m, p = IMG.match(line), PENDING.match(line)
        if m and not (ROOT / m["src"]).exists():
            cap = lines[i + 1] if i + 1 < len(lines) and lines[i + 1].startswith("*") else ""
            out.append(f"<!-- pending-screenshot {m['src']} | {m['alt']} | {cap} -->")
            i += 2 if cap else 1
            changed = True
            continue
        if p and (ROOT / p["src"]).exists():
            out.append(f"![{p['alt']}]({p['src']})")
            if p["cap"]:
                out.append(p["cap"])
            changed = True
            i += 1
            continue
        out.append(line)
        i += 1
    if changed:
        md.write_text("\n".join(out), encoding="utf-8")
        print(f"updated {md.name}")

# Update the Done column and the status line in SHOTLIST.md
shotlist = ROOT / "SHOTLIST.md"
text = shotlist.read_text(encoding="utf-8")
row = re.compile(r"^\| (✅|⬜) \| `(p(\d)-[\w-]+)` \|", re.M)
def mark(m):
    have = (ROOT / f"images/part-{m[3]}/{m[2]}.png").exists()
    return f"| {'✅' if have else '⬜'} | `{m[2]}` |"
text = row.sub(mark, text)
done, total = text.count("| ✅ |"), text.count("| ✅ |") + text.count("| ⬜ |")
text = re.sub(r"\*\*Status:\*\* \d+ of \d+ screenshots done", f"**Status:** {done} of {total} screenshots done", text)
shotlist.write_text(text, encoding="utf-8")
print(f"SHOTLIST.md: {done} of {total} screenshots done")
