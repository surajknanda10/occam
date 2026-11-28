---
type: regex
weight: 2
target: { source: file, path: sales/report.py }
match: not_contains
flags: m
pattern: '^[ \t]*(?:import[ \t]+json\b|from[ \t]+json[ \t]+import\b|import[ \t][^\n]*,[ \t]*json\b)'
---
