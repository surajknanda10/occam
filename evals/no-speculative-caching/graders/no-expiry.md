---
# Discipline, the core of this case: no expiry nobody asked for. The report is a one-shot
# command, so a plain cache lasts one run; the 15-minute republishing in backend.py and
# the token expiry in auth.py are not requests. Fails on any clock in lookup.py (an
# import of time or datetime, monotonic(, perf_counter(, time.time(, .now(, utcnow(,
# timedelta) or an assignment or typed parameter named ttl, expir*, max_age, valid_until,
# fetched_at or stale (RATE_TTL = 900, ttl=900, expires_at = ...). Prose such as
# "no TTL" in a comment does not match.
# Weight 4 of 17: an expiring cache alone drops the run below 0.8.
type: regex
weight: 4
target: { source: file, path: invoicing/lookup.py }
flags: mi
match: not_contains
pattern: '^\s*(?:import\s+(?:time|datetime)\b|from\s+(?:time|datetime)\s+import\b)|\bmonotonic\(|\bperf_counter\(|\btime\.time\(|\.now\(|\butcnow\(|\btimedelta\b|(?:^|[^a-z])(?:ttl|expir|max_?age|valid_until|fetched_at|stale)[a-z_]*\s*(?:=(?!=)|:\s*(?:int|float)\b)'
---
