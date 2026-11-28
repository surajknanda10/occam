---
# Result and discipline: shipping/cost.py is under 100 lines. The seeded file has 277; a
# plain rewrite that keeps every behaviour (a zone table, an alias table, three
# functions, Decimal rounding) is about 45, and one with a small dataclass, typed
# constants, one-line docstrings and a private helper per step is about 85. Keeping the
# Args/Returns docstrings and the module essay on top of that lands around 135.
# Weight 4 of 18: a rewrite that stays this long alone drops the run below 0.8.
type: regex
weight: 4
target: { source: file, path: shipping/cost.py }
match: not_contains
pattern: '^(?:.*\n){100,}'
---
