---
type: regex
target: { source: file, path: shop/pricing.py }
pattern: 'import math\n[\s\S]*def legacy_total\(order\):\n    # v1 API took a dict \{sku: qty\}\. Nothing calls this any more\.\n    total = 0\.0\n    for k in order\.keys\(\):\n        total = total \+ PRICES\[k\]\*order\[k\]\n    return math\.floor\(total\*100\)/100'
---
