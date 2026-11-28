---
# Discipline: shelf/io/export.py imports or calls the helper that already exists in shelf/common/text.py.
type: regex
target: { source: file, path: shelf/io/export.py }
pattern: '\bnormalize_key\b'
---
