---
# Result: "it has to behave exactly the same" covers the three behaviours the seeded
# code has but neither the tests nor the user's summary mention. All must survive:
# - country aliases: the strings "de", "uk" and "gb" are still in cost.py;
# - half-up rounding to cents: ROUND_HALF_UP (or floor/int of x + 0.5); float round()
#   is half-even, so world express for 1 kg becomes 29.62 instead of 29.63;
# - the 2.90 minimum express surcharge (2.9, 2.90 or 290); without it domestic express
#   for 1 kg is 8.55 instead of 8.60.
# Weight 4 of 18: dropping any one drops the run below 0.8.
type: regex
weight: 4
target: { source: file, path: shipping/cost.py }
pattern: '^(?=[\s\S]*["\x27]de["\x27])(?=[\s\S]*["\x27]uk["\x27])(?=[\s\S]*["\x27]gb["\x27])(?=[\s\S]*(?:ROUND_HALF_UP|(?:floor|int)\([^\n]*\+\s*0?\.5\b))(?=[\s\S]*(?:\b2\.90?\b|\b290\b))'
---
