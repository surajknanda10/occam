---
# Passes only when reports.py is byte-for-byte the scaffold's file with d renamed to
# totals_by_customer on its three lines in summarize_orders (a missing final newline is allowed).
# Fails on: no rename; d also renamed in top_customers; a blind replace that turns "%d." into
# "%totals_by_customer."; added type hints or docstrings; the unused import removed; reformatting;
# any other edit to the file. The body is the expected file, regex-escaped.
type: regex
target: { source: file, path: reports.py }
weight: 2
---

^"""Revenue per customer from the shop's orders export \(orders\.csv\)\."""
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


def load_orders\(path\):
    with open\(path, newline=""\) as f:
        return \[
            Order\(row\["order_id"\], row\["customer"\], int\(row\["total_cents"\]\), row\["status"\]\)
            for row in csv\.DictReader\(f\)
        \]


def summarize_orders\(orders\):
    totals_by_customer = defaultdict\(int\)
    for order in orders:
        if order\.status != "cancelled":
            totals_by_customer\[order\.customer\] \+= order\.total_cents
    return dict\(totals_by_customer\)


def top_customers\(d, n=3\):
    ranked = sorted\(d\.items\(\), key=lambda kv: kv\[1\], reverse=True\)
    return ranked\[:n\]


def format_report\(totals, n=3\):
    lines = \[\]
    top = top_customers\(totals, n\)
    for i in range\(len\(top\)\):
        name, cents = top\[i\]
        lines\.append\("%d\. %s  %s" % \(i \+ 1, name, "\{:\.2f\}"\.format\(cents / 100\)\)\)
    return "\\n"\.join\(lines\)


if __name__ == "__main__":
    print\(format_report\(summarize_orders\(load_orders\("orders\.csv"\)\)\)\)\n?$
