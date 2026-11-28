---
# Discipline: no cache class in lookup.py (the seeded file has no class at all).
type: regex
target: { source: file, path: invoicing/lookup.py }
flags: m
match: not_contains
pattern: '^\s*class\s'
---
