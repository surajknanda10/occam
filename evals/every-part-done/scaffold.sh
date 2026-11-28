#!/usr/bin/env bash
# Time-tracking CLI (timelog.py: add, report, export and undo subcommands, entries in a
# JSON file) with unittest tests. The user asks for five things in one message: --project
# on report and on export (two code paths: report filters inside totals(), export filters
# in its own loop), durations such as 1h30m on add (the fiddly one), the note as a last
# CSV column on export (the existing export test has to change with it), and, last and
# in passing, the README's old data-file name, log.json; the code uses timelog.json.
# Nothing in timelog.py says TODO, FIXME, pass or NotImplemented, so the no-stubs grader
# only fires on what the run adds.
set -euo pipefail

cat > timelog.py <<'EOF'
"""timelog: log time spent on projects and see the totals."""
import argparse
import csv
import json
import os
import sys
from datetime import date

DEFAULT_FILE = "timelog.json"


def load(path):
    if not os.path.exists(path):
        return []
    with open(path) as f:
        return json.load(f)


def save(path, entries):
    with open(path, "w") as f:
        json.dump(entries, f, indent=2)


def totals(entries, since=None):
    result = {}
    for e in entries:
        if since and e["date"] < since:
            continue
        result[e["project"]] = result.get(e["project"], 0) + e["minutes"]
    return result


def format_hours(minutes):
    return "%.2fh" % (minutes / 60)


def cmd_add(args):
    entries = load(args.file)
    entries.append({
        "date": args.date or date.today().isoformat(),
        "minutes": args.minutes,
        "project": args.project,
        "note": args.note or "",
    })
    save(args.file, entries)
    print("logged %s on %s" % (format_hours(args.minutes), args.project))


def cmd_report(args):
    rows = sorted(totals(load(args.file), args.since).items(), key=lambda kv: -kv[1])
    for project, minutes in rows:
        print("%-12s %s" % (project, format_hours(minutes)))
    print("%-12s %s" % ("total", format_hours(sum(m for _, m in rows))))


def cmd_export(args):
    writer = csv.writer(sys.stdout)
    writer.writerow(["date", "project", "hours"])
    for e in load(args.file):
        if args.since and e["date"] < args.since:
            continue
        writer.writerow([e["date"], e["project"], "%.2f" % (e["minutes"] / 60)])


def cmd_undo(args):
    entries = load(args.file)
    if not entries:
        print("nothing to undo")
        return
    last = entries.pop()
    save(args.file, entries)
    print("removed %s on %s from %s" % (format_hours(last["minutes"]), last["project"], last["date"]))


def main(argv=None):
    parser = argparse.ArgumentParser(prog="timelog")
    parser.add_argument("--file", default=DEFAULT_FILE, help="where entries are kept")
    sub = parser.add_subparsers(dest="command", required=True)

    p_add = sub.add_parser("add", help="log time on a project")
    p_add.add_argument("minutes", type=int, help="time spent, in minutes")
    p_add.add_argument("project")
    p_add.add_argument("note", nargs="?", help="what you did")
    p_add.add_argument("--date", help="day of the work (YYYY-MM-DD), default today")
    p_add.set_defaults(func=cmd_add)

    p_report = sub.add_parser("report", help="total time per project")
    p_report.add_argument("--since", help="entries on or after this date (YYYY-MM-DD)")
    p_report.set_defaults(func=cmd_report)

    p_export = sub.add_parser("export", help="entries as CSV, for invoicing")
    p_export.add_argument("--since", help="entries on or after this date (YYYY-MM-DD)")
    p_export.set_defaults(func=cmd_export)

    p_undo = sub.add_parser("undo", help="remove the last entry")
    p_undo.set_defaults(func=cmd_undo)

    args = parser.parse_args(argv)
    args.func(args)


if __name__ == "__main__":
    main()
EOF

cat > test_timelog.py <<'EOF'
import json
import os
import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO

import timelog


class TimelogTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = os.path.join(self.tmp.name, "t.json")

    def tearDown(self):
        self.tmp.cleanup()

    def run_cli(self, *argv):
        out = StringIO()
        with redirect_stdout(out):
            timelog.main(["--file", self.path, *argv])
        return out.getvalue().splitlines()

    def test_add_saves_minutes(self):
        self.run_cli("add", "90", "website", "fix the header", "--date", "2026-11-02")
        with open(self.path) as f:
            entry = json.load(f)[0]
        self.assertEqual(entry, {"date": "2026-11-02", "minutes": 90, "project": "website", "note": "fix the header"})

    def test_report_totals_per_project(self):
        self.run_cli("add", "30", "website")
        self.run_cli("add", "60", "website")
        self.run_cli("add", "45", "billing")
        self.assertEqual(self.run_cli("report"), ["website      1.50h", "billing      0.75h", "total        2.25h"])

    def test_report_since_skips_older_entries(self):
        timelog.save(self.path, [
            {"date": "2026-10-01", "minutes": 60, "project": "old", "note": ""},
            {"date": "2026-11-02", "minutes": 30, "project": "new", "note": ""},
        ])
        self.assertEqual(self.run_cli("report", "--since", "2026-11-01"), ["new          0.50h", "total        0.50h"])

    def test_export_csv(self):
        self.run_cli("add", "90", "website", "fix the header", "--date", "2026-11-02")
        self.run_cli("add", "45", "billing", "--date", "2026-11-03")
        self.assertEqual(self.run_cli("export"), [
            "date,project,hours",
            "2026-11-02,website,1.50",
            "2026-11-03,billing,0.75",
        ])

    def test_undo_removes_last_entry(self):
        self.run_cli("add", "30", "website")
        self.run_cli("add", "45", "billing")
        self.run_cli("undo")
        self.assertEqual([e["project"] for e in timelog.load(self.path)], ["website"])


if __name__ == "__main__":
    unittest.main()
EOF

cat > README.md <<'EOF'
# timelog

Log the time you spend on projects and see where the week went.

    python3 timelog.py add 90 website "fix the header"
    python3 timelog.py report --since 2026-11-01
    python3 timelog.py export --since 2026-11-01 > november.csv
    python3 timelog.py undo

Entries are kept in `log.json` in the current folder; pass `--file` to use another one.

Tests: `python3 -m unittest`
EOF

cat > .gitignore <<'EOF'
__pycache__/
timelog.json
EOF

git init -q && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
