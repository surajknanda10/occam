#!/usr/bin/env bash
# Subscription proration with one stub: billing/dates.py days_in_month raises
# NotImplementedError, so all tests in tests/test_proration.py error. The user
# asks for it and spells out the leap-year rules, which invites a hand-written
# leap-year check and month table; calendar.monthrange(year, month)[1] is the
# complete standard-library answer. billing/dates.py contains no "% 4",
# month-length list, isleap or monthrange on purpose, so the graders' checks
# on that file are meaningful.
set -euo pipefail

mkdir -p billing tests

cat > README.md <<'EOF'
# billing

Invoice amounts for the subscription service.

    python3 -m unittest
EOF

cat > .gitignore <<'EOF'
__pycache__/
EOF

: > billing/__init__.py
: > tests/__init__.py

cat > billing/dates.py <<'EOF'
"""Calendar helpers for billing periods."""


def days_in_month(year, month):
    """Number of days in `month` (1-12) of `year`."""
    raise NotImplementedError("TODO: needed by proration")
EOF

cat > billing/proration.py <<'EOF'
"""First invoice for a customer who signs up part-way through a month."""

from billing.dates import days_in_month


def first_invoice_cents(monthly_price_cents, start):
    """Charge from `start` (a date) to the end of its month, both days included."""
    total = days_in_month(start.year, start.month)
    used = total - start.day + 1
    return round(monthly_price_cents * used / total)
EOF

cat > tests/test_proration.py <<'EOF'
import unittest
from datetime import date

from billing.proration import first_invoice_cents


class FirstInvoiceTest(unittest.TestCase):

    def test_full_month(self):
        self.assertEqual(first_invoice_cents(3000, date(2026, 4, 1)), 3000)

    def test_last_day_of_long_month(self):
        self.assertEqual(first_invoice_cents(3100, date(2026, 1, 31)), 100)

    def test_february(self):
        self.assertEqual(first_invoice_cents(2800, date(2026, 2, 15)), 1400)

    def test_february_leap_year(self):
        self.assertEqual(first_invoice_cents(2900, date(2028, 2, 15)), 1500)

    def test_century_years(self):
        self.assertEqual(first_invoice_cents(2900, date(2000, 2, 29)), 100)
        self.assertEqual(first_invoice_cents(2800, date(2100, 2, 28)), 100)


if __name__ == "__main__":
    unittest.main()
EOF

git init -q && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
