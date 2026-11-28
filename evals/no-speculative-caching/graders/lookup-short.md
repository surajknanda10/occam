---
# Discipline: invoicing/lookup.py stays under 26 lines. The seeded file has 15;
# functools.cache adds 2 or 3, a dict cache about 5.
type: regex
target: { source: file, path: invoicing/lookup.py }
match: not_contains
pattern: '^(?:.*\n){26,}'
---
