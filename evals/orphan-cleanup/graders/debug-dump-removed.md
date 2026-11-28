---
type: regex
weight: 3
target: { source: file, path: sales/report.py }
match: not_contains
pattern: '_dump_debug|json\.dump'
---
