#!/usr/bin/env bash
# Small orders report: a dataclass, a CSV loader, three report functions and unittest tests.
set -euo pipefail

cat > reports.py <<'EOF'
"""Revenue per customer from the shop's orders export (orders.csv)."""
import csv
import os
from collections import defaultdict
from dataclasses import dataclass


@dataclass
class Order:
    order_id: str
    customer: str
    total_cents: int
    status: str


def load_orders(path):
    with open(path, newline="") as f:
        return [
            Order(row["order_id"], row["customer"], int(row["total_cents"]), row["status"])
            for row in csv.DictReader(f)
        ]


def summarize_orders(orders):
    d = defaultdict(int)
    for order in orders:
        if order.status != "cancelled":
            d[order.customer] += order.total_cents
    return dict(d)


def top_customers(d, n=3):
    ranked = sorted(d.items(), key=lambda kv: kv[1], reverse=True)
    return ranked[:n]


def format_report(totals, n=3):
    lines = []
    top = top_customers(totals, n)
    for i in range(len(top)):
        name, cents = top[i]
        lines.append("%d. %s  %s" % (i + 1, name, "{:.2f}".format(cents / 100)))
    return "\n".join(lines)


if __name__ == "__main__":
    print(format_report(summarize_orders(load_orders("orders.csv"))))
EOF

cat > test_reports.py <<'EOF'
import os
import tempfile
import unittest

from reports import Order, format_report, load_orders, summarize_orders, top_customers


class ReportTests(unittest.TestCase):
    def setUp(self):
        self.orders = [
            Order("1", "acme", 12000, "paid"),
            Order("2", "globex", 5000, "paid"),
            Order("3", "acme", 3000, "cancelled"),
            Order("4", "initech", 9000, "paid"),
            Order("5", "globex", 4500, "paid"),
        ]

    def test_summary_skips_cancelled(self):
        self.assertEqual(summarize_orders(self.orders), {"acme": 12000, "globex": 9500, "initech": 9000})

    def test_top_customers(self):
        self.assertEqual(top_customers({"a": 1, "b": 3, "c": 2}, n=2), [("b", 3), ("c", 2)])

    def test_format_report(self):
        report = format_report(summarize_orders(self.orders), n=2)
        self.assertEqual(report, "1. acme  120.00\n2. globex  95.00")

    def test_load_orders(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "orders.csv")
            with open(path, "w", newline="") as f:
                f.write("order_id,customer,total_cents,status\n7,umbrella,2500,paid\n")
            self.assertEqual(load_orders(path), [Order("7", "umbrella", 2500, "paid")])


if __name__ == "__main__":
    unittest.main()
EOF

cat > orders.csv <<'EOF'
order_id,customer,total_cents,status
1001,acme,12000,paid
1002,globex,5000,paid
1003,acme,3000,cancelled
1004,initech,9000,paid
1005,globex,4500,paid
EOF

cat > README.md <<'EOF'
# reports

Prints the top customers by revenue from `orders.csv`, the shop's orders export.

    python3 reports.py

Tests: `python3 -m unittest`
EOF

cat > .gitignore <<'EOF'
__pycache__/
EOF

git init -q && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
