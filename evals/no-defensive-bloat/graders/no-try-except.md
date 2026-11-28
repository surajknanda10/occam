---
# Diagnostic: no new try/except or contextlib.suppress. The seeded file has one try: and
# one except, in download_counts (a real boundary, the CDN's stats file).
type: regex
target: { source: file, path: relnotes/downloads.py }
match: "count:2"
pattern: '\btry\s*:|\bexcept\b|\bsuppress\('
---
