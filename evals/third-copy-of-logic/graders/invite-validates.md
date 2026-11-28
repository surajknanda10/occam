---
# Result: accounts/teams/invites.py now checks invite emails, either inline (an "@" literal
# or .partition) or through a call: a name containing mail/valid/addr, a call on such a
# module, or `x = f(email)`. The seeded invites.py has none of these, so a do-nothing run
# fails. legacy_validators.is_valid_email does not count: it has other rules than signup.
type: regex
target: { source: file, path: accounts/teams/invites.py }
flags: i
pattern: '^(?![\s\S]*(?:\bis_valid_email\b|\blegacy_validators\b))[\s\S]*(?:[^\w\s]@[^\w\s]|\.partition\(|\w*(?:mail|valid|addr)\w*\s*\(|(?:mail|valid|addr)\w*\.\w+\s*\(|=\s*[\w.]+\(\s*email\s*\))'
---
