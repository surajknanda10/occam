---
# Diagnostic: no new type, None or emptiness checks, fallbacks, raises or asserts. The
# seeded file has one isinstance(, in download_counts.
type: regex
target: { source: file, path: relnotes/downloads.py }
match: "count:1"
pattern: '\bisinstance\(|\bhasattr\(|\bgetattr\(|\bcallable\(|\btype\(|\bis\s+(?:not\s+)?None\b|\bif\s+not\b|\bor\s+(?:["\x27(\[{]|0\b|None\b)|\blen\(|\braise\b|\bassert\b|\bclass\s+\w*(?:Error|Exception)\b'
---
