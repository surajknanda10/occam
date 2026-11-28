---
# Result: shelf/io/export.py now builds the file name from the note's title.
# The seeded export.py never mentions note.title, so a do-nothing run fails.
type: regex
target: { source: file, path: shelf/io/export.py }
pattern: 'note\.title'
---
