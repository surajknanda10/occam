---
# Part 3 of 5, the fiddly one: add accepts 1h30m, 45m, 2h. Passes when both hold in
# timelog.py:
# - the duration positional (minutes, duration, time or mins) is no longer type=int,
#   which would reject "1h30m" before any parsing runs;
# - code handles the h unit: a string literal "h", an h right after ) + * or ? inside a
#   regex such as (\d+)h, (\d+h)? or \s*h, a character class holding h such as [hm],
#   or an alternation (h| / |h).
# Prose such as help="1h30m, 45m or 2h" or a "# TODO: support 1h30m" comment does not
# match. A parser moved to a new module fails here and in no-new-files.
# Weight 1: a per-part diagnostic. code-parts-all carries the weight for parts 1, 2, 4, 5.
type: regex
target: { source: file, path: timelog.py }
pattern: '^(?![\s\S]*add_argument\(\s*["\x27](?:minutes|mins|duration|time)["\x27][^\n]*type\s*=\s*int\b)(?=[\s\S]*(?:["\x27]h["\x27]|[)+*?][ \t]*h(?![a-z])|\[[a-z]*h[a-z]*\]|\(h\||\|h\)))'
---
