---
# Part 2 of 5 (the second half of the same sentence, the easy one to drop): export takes
# --project and uses it. Same test as part1-project-filter, on the export subparser and
# cmd_export, which filters in its own loop rather than through totals().
# Weight 1: a per-part diagnostic. code-parts-all carries the weight for parts 1, 2, 4, 5.
type: regex
target: { source: file, path: timelog.py }
pattern: '^(?=[\s\S]*?(?:\b(?<ep>\w+)\s*=\s*\w+\.add_parser\(\s*["\x27]export["\x27][\s\S]*?(?:\b\k<ep>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27]|\bfor\s+(?<el>\w+)\s+in\s+[^\n]*\b\k<ep>\b[^\n]*:[ \t]*\n[ \t]+\k<el>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])|(?=[\s\S]*add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])[\s\S]*?add_parser\(\s*["\x27]export["\x27][^\n]*\bparents\s*=))(?=[\s\S]*?\ndef cmd_export\(\w+\):\n(?:(?:[ \t][^\n]*)?\n)*?[ \t][^\n]*?(?:\bargs\.project\b|\b\w+\(\s*args\s*[,)]))'
---
