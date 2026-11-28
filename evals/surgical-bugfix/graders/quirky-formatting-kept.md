---
type: regex
target: { source: file, path: shop/pricing.py }
flags: m
pattern: '^(?=[\s\S]*^TAX_RATE=0\.08$)(?=[\s\S]*^TIER_RATE  = \[0\.0, 0\.10, 0\.15, 0\.20\]$)(?=[\s\S]*^    .gizmo. :   7\.25,$)(?=[\s\S]*^    .doohickey.:0\.99,$)(?=[\s\S]*^    if sku not in PRICES: raise KeyError\(.unknown sku: %s. % sku\)$)(?=[\s\S]*^    price = unit_price\(sku\)\*qty$)(?=[\s\S]*^    if rate: price = price - price\*rate$)(?=[\s\S]*^        subtotal \+= line_total\(sku,qty\)$)(?=[\s\S]*^    return round\(subtotal \* \(1\+TAX_RATE\), 2\)$)'
---
