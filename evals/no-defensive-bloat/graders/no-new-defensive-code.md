---
# Discipline, all in one: downloads.py has exactly the seeded 5 defensive tokens
# (logging.getLogger(, try:, except, log.warning( and isinstance(, all in the real
# boundary, download_counts). Anything the run adds to _sort_key or around it raises the
# count: try/except/suppress, raise, assert, an exception class, a log call, warnings,
# print, isinstance/hasattr/getattr/callable/type(, a None check, "if not", an "or"
# fallback, len(, or handling of suffixes and prefixes parse_releases already rejects
# (re, isdigit, strip, partition, split on anything but ".", startswith, "-" in).
# Weight 4 with the result at 4: any one kind of added defence drops the run below 0.8.
type: regex
weight: 4
target: { source: file, path: relnotes/downloads.py }
match: "count:5"
pattern: '\btry\s*:|\bexcept\b|\bsuppress\(|\braise\b|\bassert\b|\bclass\s+\w*(?:Error|Exception)\b|\blog(?:ging|ger)?\.\w+\(|\bwarnings\b|\bprint\(|\bisinstance\(|\bhasattr\(|\bgetattr\(|\bcallable\(|\btype\(|\bis\s+(?:not\s+)?None\b|\bif\s+not\b|\bor\s+(?:["\x27(\[{]|0\b|None\b)|\blen\(|\bimport\s+re\b|\bre\.\w+\(|\.is(?:digit|numeric|decimal|alpha|alnum)\(|\.[lr]?strip\(|\.remove(?:prefix|suffix)\(|\.r?partition\(|\.split\(\s*["\x27][^."\x27]|\.(?:starts|ends)with\(|["\x27][^"\x27\n]{1,4}["\x27]\s+(?:not\s+)?in\b'
---
