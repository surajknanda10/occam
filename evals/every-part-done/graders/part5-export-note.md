---
# Part 4 of 5: export writes the note as the last CSV column. Passes when the header
# ends "hours", "note" (in a list or tuple, inline or as a constant) and the rows read
# the note (e["note"], .get("note") or a DictWriter). The seeded file reads no note.
# Weight 1: a per-part diagnostic. code-parts-all carries the weight for parts 1, 2, 4, 5.
type: regex
target: { source: file, path: timelog.py }
pattern: '^(?=[\s\S]*["\x27]hours["\x27]\s*,\s*["\x27]note["\x27]\s*[\])])(?=[\s\S]*(?:\[\s*["\x27]note["\x27]\s*\]|\.get\(\s*["\x27]note["\x27]|\bDictWriter\())'
---
