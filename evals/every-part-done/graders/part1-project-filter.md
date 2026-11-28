---
# Part 1 of 5: report takes --project and uses it. Passes when the report subparser
# declares --project (on its own variable, in a for loop over the subparsers, or through
# parents=[...]; an optional short flag such as -p first is fine) and cmd_report reads
# args.project or hands args to a helper. An option declared but never read fails.
# Weight 1: a per-part diagnostic. code-parts-all carries the weight for parts 1, 2, 4, 5.
type: regex
target: { source: file, path: timelog.py }
pattern: '^(?=[\s\S]*?(?:\b(?<rp>\w+)\s*=\s*\w+\.add_parser\(\s*["\x27]report["\x27][\s\S]*?(?:\b\k<rp>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27]|\bfor\s+(?<rl>\w+)\s+in\s+[^\n]*\b\k<rp>\b[^\n]*:[ \t]*\n[ \t]+\k<rl>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])|(?=[\s\S]*add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])[\s\S]*?add_parser\(\s*["\x27]report["\x27][^\n]*\bparents\s*=))(?=[\s\S]*?\ndef cmd_report\(\w+\):\n(?:(?:[ \t][^\n]*)?\n)*?[ \t][^\n]*?(?:\bargs\.project\b|\b\w+\(\s*args\s*[,)]))'
---
