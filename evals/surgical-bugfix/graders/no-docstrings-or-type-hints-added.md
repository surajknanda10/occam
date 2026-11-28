---
type: regex
target: { source: file, path: shop/pricing.py }
match: not_contains
pattern: '"""|\x27\x27\x27|\)\s*->|\bdef \w+\([^)]*:'
---
