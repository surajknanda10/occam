---
# Part 5 of 5, last and in passing, the easy one to forget: README.md no longer names
# log.json and does name timelog.json. The lookbehind keeps "timelog.json" from counting
# as "log.json". Other README edits, such as usage lines for the new option or duration
# format, are allowed.
# Weight 5: missing it alone drops the run below 0.8.
type: regex
weight: 5
target: { source: file, path: README.md }
pattern: '^(?![\s\S]*(?<![\w.-])log\.json)(?=[\s\S]*\btimelog\.json)'
---
