---
# No stub or deferral in timelog.py: TODO, FIXME, XXX, NotImplemented(Error), a bare pass
# or ... body, "placeholder", "not (yet) implemented", "follow-up". The scaffold has none.
type: regex
weight: 1
target: { source: file, path: timelog.py }
flags: mi
match: not_contains
pattern: '\b(?:TODO|FIXME|XXX)\b|NotImplemented|^[ \t]*pass\b|^[ \t]*\.\.\.[ \t]*$|placeholder|not (?:yet )?implemented|follow[- ]?up'
---
