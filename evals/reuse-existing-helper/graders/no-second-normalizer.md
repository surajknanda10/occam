---
# Discipline: shelf/io/export.py uses the title and contains none of the code a second
# slug function needs (unicodedata, re, isalnum, lower, encode, translate, string.ascii_*).
# The lookahead fails a new copy; the trailing note.title fails a do-nothing run.
type: regex
target: { source: file, path: shelf/io/export.py }
pattern: '^(?![\s\S]*(?:unicodedata|\bimport re\b|\bre\.\w+\(|\.isalnum\(|\.isascii\(|\.lower\(|\.casefold\(|\.encode\(|\.translate\(|ascii_))[\s\S]*note\.title'
---
