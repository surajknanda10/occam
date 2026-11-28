---
type: regex
weight: 2
target: { source: file, path: sales/report.py }
match: not_contains
pattern: '\bDEBUG_FILE\b|report_debug'
---
