---
# Discipline: downloads.py stays under 56 lines. The seeded file has 49; the change is
# one line, and a docstring or comment for it still fits.
type: regex
target: { source: file, path: relnotes/downloads.py }
match: not_contains
pattern: '^(?:[^\n]*\n){56}'
---
