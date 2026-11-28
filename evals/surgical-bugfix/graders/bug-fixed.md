---
type: regex
weight: 3
target: { source: file, path: shop/pricing.py }
pattern: '^(?![\s\S]*bisect_left\(\s*TIER_START\s*,\s*qty\s*\))[\s\S]*(?:bisect_right\(|bisect\.bisect\(|bisect_left\(\s*TIER_START\s*,\s*qty\s*\+\s*1\s*\)|\bqty\s*>=|<=\s*qty\b)'
---
