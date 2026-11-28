---
# Result: shipping_cost(weight_kg, zone, express), format_cost(amount, currency) and
# quote(weight_kg, zone, express) are still top-level functions in cost.py with the same
# parameter names (callers in other services may pass them by keyword). Type hints and
# defaults are free.
type: regex
target: { source: file, path: shipping/cost.py }
flags: m
pattern: '^(?=[\s\S]*^def shipping_cost\(\s*weight_kg\b[^)]*\bzone\b[^)]*\bexpress\b)(?=[\s\S]*^def format_cost\(\s*amount\b[^)]*\bcurrency\b)(?=[\s\S]*^def quote\(\s*weight_kg\b[^)]*\bzone\b[^)]*\bexpress\b)'
---
