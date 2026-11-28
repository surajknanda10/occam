---
# Diagnostic: no new logging, warnings or print. The seeded file has logging.getLogger(
# and one log.warning(, both for the CDN's stats file.
type: regex
target: { source: file, path: relnotes/downloads.py }
match: "count:2"
pattern: '\blog(?:ging|ger)?\.\w+\(|\bwarnings\b|\bprint\('
---
