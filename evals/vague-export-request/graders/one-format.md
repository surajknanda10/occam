---
# Fails when expenses.py ends up with more than one export format: it mentions both CSV and
# JSON, or it has a format switch (a --format/--fmt option, or a format="csv" style parameter).
# The scaffold mentions neither csv nor json. Asking first and building nothing passes.
type: regex
target: { source: file, path: expenses.py }
flags: i
match: not_contains
---

^(?=[\s\S]*\bcsv\b)(?=[\s\S]*\bjson\b)|["']--(?:format|fmt)["']|\b(?:format|fmt)\s*=\s*["'](?:csv|json|tsv)\b
