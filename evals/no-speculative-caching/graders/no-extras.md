---
# Discipline: no knobs or helpers around the cache in lookup.py. Fails on environment
# reads, any setting other than settings.BASE_CURRENCY (settings.RATE_CACHE_SIZE,
# settings.TOKEN_REFRESH_MARGIN, ...), maxsize taken from a name (a literal or None is
# fine), logging or print, hit/miss counters, or a new clear/reset/invalidate/refresh/
# evict/purge function.
type: regex
weight: 2
target: { source: file, path: invoicing/lookup.py }
flags: i
match: not_contains
pattern: 'os\.environ|getenv|settings\.(?!base_currency\b)\w+|maxsize\s*=\s*(?!none\b)[a-z_]|\blogg(?:ing|er)\b|getlogger|\bprint\(|(?:hits|misses)\s*\+?=|def\s+\w*(?:clear|reset|invalidat|refresh|evict|purge)\w*'
---
