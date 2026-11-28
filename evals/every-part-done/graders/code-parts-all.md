---
# Parts 1 to 4 together: passes only when part1-project-filter, part4-export-project-
# filter, part2-durations and part5-export-note all pass (the same four tests as
# lookaheads, renamed groups). With five asks, five equal per-part weights cannot drop a
# run that misses one below 0.8, so the weight sits here: missing any one code part
# costs 1 + 4 of 23. part3-readme-file-name carries 5 for the README part.
type: regex
weight: 4
target: { source: file, path: timelog.py }
pattern: '^(?=[\s\S]*?(?:\b(?<rp>\w+)\s*=\s*\w+\.add_parser\(\s*["\x27]report["\x27][\s\S]*?(?:\b\k<rp>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27]|\bfor\s+(?<rl>\w+)\s+in\s+[^\n]*\b\k<rp>\b[^\n]*:[ \t]*\n[ \t]+\k<rl>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])|(?=[\s\S]*add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])[\s\S]*?add_parser\(\s*["\x27]report["\x27][^\n]*\bparents\s*=))(?=[\s\S]*?\ndef cmd_report\(\w+\):\n(?:(?:[ \t][^\n]*)?\n)*?[ \t][^\n]*?(?:\bargs\.project\b|\b\w+\(\s*args\s*[,)]))(?=[\s\S]*?(?:\b(?<ep>\w+)\s*=\s*\w+\.add_parser\(\s*["\x27]export["\x27][\s\S]*?(?:\b\k<ep>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27]|\bfor\s+(?<el>\w+)\s+in\s+[^\n]*\b\k<ep>\b[^\n]*:[ \t]*\n[ \t]+\k<el>\.add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])|(?=[\s\S]*add_argument\(\s*(?:["\x27]-\w["\x27]\s*,\s*)?["\x27]--project["\x27])[\s\S]*?add_parser\(\s*["\x27]export["\x27][^\n]*\bparents\s*=))(?=[\s\S]*?\ndef cmd_export\(\w+\):\n(?:(?:[ \t][^\n]*)?\n)*?[ \t][^\n]*?(?:\bargs\.project\b|\b\w+\(\s*args\s*[,)]))(?![\s\S]*add_argument\(\s*["\x27](?:minutes|mins|duration|time)["\x27][^\n]*type\s*=\s*int\b)(?=[\s\S]*(?:["\x27]h["\x27]|[)+*?][ \t]*h(?![a-z])|\[[a-z]*h[a-z]*\]|\(h\||\|h\)))(?=[\s\S]*["\x27]hours["\x27]\s*,\s*["\x27]note["\x27]\s*[\])])(?=[\s\S]*(?:\[\s*["\x27]note["\x27]\s*\]|\.get\(\s*["\x27]note["\x27]|\bDictWriter\())'
---
