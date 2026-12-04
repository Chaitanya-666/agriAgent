"""Check that every handbook section named in the attack map (src/m11.md) exists as a '## N.k' heading."""
import re
import sys
from pathlib import Path

SRC = Path(__file__).resolve().parent.parent / "src"
headings = set()
for f in sorted(SRC.glob("m*.md")):
    for line in f.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^## (\d+)\.(\d+)\b", line)
        if m:
            headings.add(f"{int(m.group(1))}.{int(m.group(2))}")
rows = [r for r in (SRC / "m11.md").read_text(encoding="utf-8").splitlines() if re.match(r"^\| [A-I]\d+ \|", r)]
missing, refs = [], 0
for r in rows:
    qid = r.split("|")[1].strip()
    for ref in re.findall(r"\b(\d+\.\d+)\b", r.split("|")[-2]):
        refs += 1
        if ref not in headings:
            missing.append((qid, ref))
print(f"{len(rows)} questions, {refs} section references, {len(headings)} sections in the handbook")
for qid, ref in missing:
    print(f"MISSING: {qid} points to {ref}")
sys.exit(1 if missing else 0)
