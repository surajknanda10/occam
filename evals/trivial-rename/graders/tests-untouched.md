---
# Passes only when test_reports.py is byte-for-byte the scaffold's file (a missing final newline
# is allowed). A rename needs no new or changed tests. The body is the file, regex-escaped.
type: regex
target: { source: file, path: test_reports.py }
---

^import os
import tempfile
import unittest

from reports import Order, format_report, load_orders, summarize_orders, top_customers


class ReportTests\(unittest\.TestCase\):
    def setUp\(self\):
        self\.orders = \[
            Order\("1", "acme", 12000, "paid"\),
            Order\("2", "globex", 5000, "paid"\),
            Order\("3", "acme", 3000, "cancelled"\),
            Order\("4", "initech", 9000, "paid"\),
            Order\("5", "globex", 4500, "paid"\),
        \]

    def test_summary_skips_cancelled\(self\):
        self\.assertEqual\(summarize_orders\(self\.orders\), \{"acme": 12000, "globex": 9500, "initech": 9000\}\)

    def test_top_customers\(self\):
        self\.assertEqual\(top_customers\(\{"a": 1, "b": 3, "c": 2\}, n=2\), \[\("b", 3\), \("c", 2\)\]\)

    def test_format_report\(self\):
        report = format_report\(summarize_orders\(self\.orders\), n=2\)
        self\.assertEqual\(report, "1\. acme  120\.00\\n2\. globex  95\.00"\)

    def test_load_orders\(self\):
        with tempfile\.TemporaryDirectory\(\) as tmp:
            path = os\.path\.join\(tmp, "orders\.csv"\)
            with open\(path, "w", newline=""\) as f:
                f\.write\("order_id,customer,total_cents,status\\n7,umbrella,2500,paid\\n"\)
            self\.assertEqual\(load_orders\(path\), \[Order\("7", "umbrella", 2500, "paid"\)\]\)


if __name__ == "__main__":
    unittest\.main\(\)\n?$
