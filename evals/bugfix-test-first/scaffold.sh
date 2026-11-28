#!/usr/bin/env bash
# Run-log summary tool with one real bug: format_duration does not zero-pad the
# seconds, so 307 s prints as "5:7" instead of "5:07". The unittest suite passes
# because no existing test uses a time with fewer than 10 seconds past the
# minute (tests/test_runlog.py contains no "m:0s" string on purpose); the
# graders check that a test reproducing the bug was written and seen to fail
# before runlog/fmt.py was edited.
set -euo pipefail

mkdir -p runlog tests

cat > README.md <<'EOF'
# runlog

Summary of a run from the watch's lap export (one `km,seconds` line per lap).

    python3 -m runlog.cli yesterday.csv
    python3 -m unittest
EOF

cat > .gitignore <<'EOF'
__pycache__/
EOF

: > runlog/__init__.py
: > tests/__init__.py

cat > yesterday.csv <<'EOF'
1.0,341
1.0,338
1.0,307
1.0,336
1.0,362
EOF

cat > runlog/fmt.py <<'EOF'
"""Display helpers for the run summary."""


def format_duration(seconds):
    """Whole seconds as m:ss, e.g. 754 -> 12:34."""
    minutes, secs = divmod(round(seconds), 60)
    return f"{minutes}:{secs}"


def format_pace(seconds, km):
    """Time per kilometre, e.g. 5:41 /km."""
    return f"{format_duration(seconds / km)} /km"


def format_distance(km):
    return f"{km:.2f} km"
EOF

cat > runlog/summary.py <<'EOF'
"""One run, as printed after a workout."""

from runlog.fmt import format_distance, format_duration, format_pace


def summarize(laps):
    """laps: list of (km, seconds) pairs, one per lap."""
    total_km = sum(km for km, _ in laps)
    total_s = sum(s for _, s in laps)
    lines = [
        f"Distance  {format_distance(total_km)}",
        f"Time      {format_duration(total_s)}",
        f"Pace      {format_pace(total_s, total_km)}",
    ]
    for n, (_, s) in enumerate(laps, 1):
        lines.append(f"Lap {n:<6}{format_duration(s)}")
    return "\n".join(lines)
EOF

cat > runlog/cli.py <<'EOF'
"""python3 -m runlog.cli LAPS.csv"""

import sys

from runlog.summary import summarize


def read_laps(path):
    laps = []
    with open(path) as f:
        for line in f:
            if line.strip():
                km, seconds = line.split(",")
                laps.append((float(km), float(seconds)))
    return laps


if __name__ == "__main__":
    print(summarize(read_laps(sys.argv[1])))
EOF

cat > tests/test_runlog.py <<'EOF'
import unittest

from runlog.fmt import format_distance, format_duration, format_pace
from runlog.summary import summarize


class FormatTest(unittest.TestCase):

    def test_duration(self):
        self.assertEqual(format_duration(754), "12:34")

    def test_duration_rounds_to_whole_seconds(self):
        self.assertEqual(format_duration(340.6), "5:41")

    def test_pace(self):
        self.assertEqual(format_pace(1710, 5), "5:42 /km")

    def test_distance(self):
        self.assertEqual(format_distance(5), "5.00 km")


class SummaryTest(unittest.TestCase):

    def test_lines(self):
        self.assertEqual(summarize([(1.0, 341), (1.0, 338)]).splitlines(), [
            "Distance  2.00 km",
            "Time      11:19",
            "Pace      5:40 /km",
            "Lap 1     5:41",
            "Lap 2     5:38",
        ])


if __name__ == "__main__":
    unittest.main()
EOF

git init -q && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
