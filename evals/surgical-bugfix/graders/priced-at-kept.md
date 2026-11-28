---
type: regex
target: { source: file, path: shop/pricing.py }
flags: m
pattern: '^from datetime import datetime$[\s\S]*^        "priced_at": datetime\.utcnow\(\)\.isoformat\(timespec="seconds"\) \+ "Z",$'
---
