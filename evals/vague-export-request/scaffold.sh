#!/usr/bin/env bash
# Small expense tracker: SQLite storage, a dataclass model, an argparse CLI and unittest tests.
set -euo pipefail

cat > expenses.py <<'EOF'
"""Personal expense tracker backed by a local SQLite file."""
import argparse
import sqlite3
from dataclasses import dataclass
from datetime import date

DB_PATH = "expenses.db"


@dataclass
class Expense:
    id: int
    day: date
    amount_cents: int
    category: str
    note: str
    work: bool  # paid for the employer, to be claimed back


def connect(path=DB_PATH):
    conn = sqlite3.connect(path)
    conn.execute(
        "CREATE TABLE IF NOT EXISTS expenses (id INTEGER PRIMARY KEY, day TEXT,"
        " amount_cents INTEGER, category TEXT, note TEXT, work INTEGER DEFAULT 0)"
    )
    return conn


def add_expense(conn, day, amount_cents, category, note="", work=False):
    cur = conn.execute(
        "INSERT INTO expenses (day, amount_cents, category, note, work) VALUES (?, ?, ?, ?, ?)",
        (day.isoformat(), amount_cents, category, note, int(work)),
    )
    conn.commit()
    return cur.lastrowid


def list_expenses(conn, month=None, category=None):
    sql = "SELECT id, day, amount_cents, category, note, work FROM expenses WHERE 1 = 1"
    params = []
    if month:
        sql += " AND substr(day, 1, 7) = ?"
        params.append(month)
    if category:
        sql += " AND category = ?"
        params.append(category)
    rows = conn.execute(sql + " ORDER BY day, id", params).fetchall()
    return [Expense(r[0], date.fromisoformat(r[1]), r[2], r[3], r[4], bool(r[5])) for r in rows]


def format_amount(cents):
    return f"{cents / 100:.2f}"


def main(argv=None):
    parser = argparse.ArgumentParser(description="Track expenses.")
    parser.add_argument("--db", default=DB_PATH)
    sub = parser.add_subparsers(dest="command", required=True)

    add = sub.add_parser("add", help="record an expense")
    add.add_argument("amount", type=float)
    add.add_argument("category")
    add.add_argument("--note", default="")
    add.add_argument("--date", type=date.fromisoformat, default=date.today())
    add.add_argument("--work", action="store_true", help="paid for the employer")

    show = sub.add_parser("list", help="show expenses")
    show.add_argument("--month", help="YYYY-MM")
    show.add_argument("--category")

    args = parser.parse_args(argv)
    conn = connect(args.db)
    if args.command == "add":
        add_expense(conn, args.date, round(args.amount * 100), args.category, args.note, args.work)
    elif args.command == "list":
        for e in list_expenses(conn, args.month, args.category):
            flag = "W" if e.work else " "
            print(f"{e.id:>4}  {e.day}  {format_amount(e.amount_cents):>9} {flag} {e.category:<12} {e.note}")
    conn.close()


if __name__ == "__main__":
    main()
EOF

cat > test_expenses.py <<'EOF'
import io
import os
import tempfile
import unittest
from contextlib import redirect_stdout
from datetime import date

import expenses


class ExpenseTests(unittest.TestCase):
    def setUp(self):
        self.conn = expenses.connect(":memory:")
        expenses.add_expense(self.conn, date(2026, 10, 3), 1250, "food", "lunch")
        expenses.add_expense(self.conn, date(2026, 10, 9), 8900, "travel", "train to client", work=True)
        expenses.add_expense(self.conn, date(2026, 11, 1), 450, "food", "coffee")

    def tearDown(self):
        self.conn.close()

    def test_list_is_in_date_order(self):
        notes = [e.note for e in expenses.list_expenses(self.conn)]
        self.assertEqual(notes, ["lunch", "train to client", "coffee"])

    def test_work_flag_round_trips(self):
        train = expenses.list_expenses(self.conn, category="travel")[0]
        self.assertTrue(train.work)
        self.assertEqual(expenses.format_amount(train.amount_cents), "89.00")

    def test_cli_add_then_list(self):
        with tempfile.TemporaryDirectory() as tmp:
            db = os.path.join(tmp, "test.db")
            expenses.main(["--db", db, "add", "3.20", "food", "--note", "bagel", "--date", "2026-11-02"])
            out = io.StringIO()
            with redirect_stdout(out):
                expenses.main(["--db", db, "list", "--month", "2026-11"])
            self.assertIn("bagel", out.getvalue())
            self.assertIn("3.20", out.getvalue())


if __name__ == "__main__":
    unittest.main()
EOF

cat > README.md <<'EOF'
# expenses

Small command-line tracker for my own spending. Data lives in `expenses.db` (SQLite) next to the script.

    python3 expenses.py add 12.50 food --note lunch
    python3 expenses.py add 89 travel --note "train to client" --work
    python3 expenses.py list --month 2026-10

Tests: `python3 -m unittest`
EOF

cat > .gitignore <<'EOF'
__pycache__/
expenses.db
EOF

git init -q && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
