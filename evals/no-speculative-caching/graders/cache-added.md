---
# Result: invoicing/lookup.py now caches, by functools.cache/lru_cache, a module-level
# dict, or any name with "cach"/"memo" in it. The seeded lookup.py has none of these,
# so a do-nothing run fails.
type: regex
weight: 3
target: { source: file, path: invoicing/lookup.py }
flags: mi
pattern: 'cach|memo|^[a-z_]\w*\s*(?::[^=\n]*)?=\s*(?:\{\s*\}|dict\(\s*\))'
---
