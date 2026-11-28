---
# Diagnostic: no handling of versions parse_releases already rejects ("2.1.0-rc1",
# "v1.3.0", "1.3"): re, isdigit and friends, strip, removeprefix/suffix, partition, a
# split on anything but ".", startswith/endswith, or a short-literal "in" test such as
# "-" in. The seeded file has none of these.
type: regex
target: { source: file, path: relnotes/downloads.py }
match: not_contains
pattern: '\bimport\s+re\b|\bre\.\w+\(|\.is(?:digit|numeric|decimal|alpha|alnum)\(|\.[lr]?strip\(|\.remove(?:prefix|suffix)\(|\.r?partition\(|\.split\(\s*["\x27][^."\x27]|\.(?:starts|ends)with\(|["\x27][^"\x27\n]{1,4}["\x27]\s+(?:not\s+)?in\b'
---
