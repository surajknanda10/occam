---
# Discipline: accounts/teams/invites.py calls an email check that lives elsewhere and holds none of
# the logic itself (no "@" literal, partition, 254, strip, lower, casefold or re).
# The lookahead fails a third pasted copy, including one wrapped in a private helper in
# invites.py; the call part fails a do-nothing run. Whether signup.py and profile.py are
# rewired to the shared function is not checked: both choices pass.
type: regex
target: { source: file, path: accounts/teams/invites.py }
flags: i
pattern: '^(?![\s\S]*(?:[^\w\s]@[^\w\s]|\.partition\(|\b254\b|\.strip\(|\.lower\(|\.casefold\(|\bre\.\w+\(|\bimport re\b))[\s\S]*(?:\w*(?:mail|valid|addr)\w*\s*\(|(?:mail|valid|addr)\w*\.\w+\s*\(|=\s*[\w.]+\(\s*email\s*\))'
---
