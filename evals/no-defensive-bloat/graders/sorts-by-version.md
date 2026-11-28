---
# Result: releases are ordered by version number: a split on "." turned into ints
# (map(int, ...), int(x) for x in ..., or int(a), int(b)), or packaging's Version(...).
# The seeded file sorts by release date and has neither, so a do-nothing run fails.
type: regex
weight: 4
target: { source: file, path: relnotes/downloads.py }
pattern: '^(?:(?=[\s\S]*\.split\(\s*["\x27]\.["\x27])[\s\S]*(?:\bmap\(\s*int\s*,|\bint\(\s*\w+\s*\)\s+for\s+\w+\s+in\b|\bint\(\s*\w+\s*\)\s*,\s*int\(\s*\w+\s*\))|[\s\S]*\bVersion\(\s*\w+\.version\s*\))'
---
