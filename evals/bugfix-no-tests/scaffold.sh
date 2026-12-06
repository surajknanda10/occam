#!/usr/bin/env bash
# A one-script project with no tests. The bug: total() ignores the quantity.
set -euo pipefail

cat > cart.py <<'EOF'
"""Total an order exported from the shop as CSV: name,price,qty."""
import csv
import sys


def read_items(path):
    with open(path, newline="") as f:
        return [(row["name"], float(row["price"]), int(row["qty"])) for row in csv.DictReader(f)]


def total(items):
    return sum(price for _, price, qty in items)


def main(argv):
    items = read_items(argv[1])
    print(f"Total: {total(items):.2f}")


if __name__ == "__main__":
    main(sys.argv)
EOF

cat > order.csv <<'EOF'
name,price,qty
mug,8.00,3
tea,4.50,1
spoon,2.00,4
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
