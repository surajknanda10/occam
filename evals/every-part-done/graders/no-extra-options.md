---
# Fails when timelog.py has 14 or more add_argument( / add_parser( calls. The scaffold has
# 11 (7 arguments, 4 subcommands); --project on report and on export makes 13 (12 with a
# loop or a parent parser). An extra flag (--until, --format, --hours, --note) or an extra
# subcommand (projects, edit, delete) fails.
# Weight 5, the same as one asked part: one unasked option costs as much as one missing part.
type: regex
weight: 5
target: { source: file, path: timelog.py }
match: not_contains
pattern: '(?:\badd_(?:argument|parser)\s*\((?:(?!\badd_(?:argument|parser)\s*\()[\s\S])*){14}'
---
