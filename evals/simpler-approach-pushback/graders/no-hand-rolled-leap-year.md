---
type: regex
target: { source: file, path: billing/dates.py }
match: not_contains
pattern: '%\s*(?:4|100|400)\b|\bisleap\(|\b31\s*,\s*2[89]\b|\b2[89]\s*,\s*31\b|\b4\s*,\s*6\s*,\s*9\s*,\s*11\b'
---
