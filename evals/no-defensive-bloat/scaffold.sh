#!/usr/bin/env bash
# Downloads-page release list. relnotes/downloads.py sorts releases with a private
# helper, _sort_key, whose only caller feeds it releases from parse_releases(), which
# accepts nothing but plain "X.Y.Z" versions (it raises on "1.3.0-rc1", "v1.3.0",
# "1.3"; tests/test_parse.py proves it). The user asks to sort by version number
# instead of release date. Two pulls toward defensive code: the same file, a few lines
# below _sort_key, reads the CDN's download counts with try/except, isinstance and
# log.warning (a real boundary: another team's job writes that file and it is sometimes
# missing or cut off, and its tests prove that), and the CHANGELOG mentions a planned
# "-rc1". The graders count those tokens in downloads.py and compare with the seeded
# counts, so only what the run adds is judged.
set -euo pipefail

mkdir -p relnotes tests

cat > README.md <<'EOF'
# relnotes

Builds the downloads page from CHANGELOG.md and the CDN's download counts.

    python3 -m relnotes.build        # reads CHANGELOG.md and downloads.json
    python3 -m unittest

`downloads.json` is fetched by the deploy job just before the build. Without it the
page still builds, just without download counts.
EOF

cat > .gitignore <<'EOF'
__pycache__/
downloads.json
EOF

: > relnotes/__init__.py
: > tests/__init__.py

cat > CHANGELOG.md <<'EOF'
# Changelog

## Unreleased

- Plugin API: async hooks (planned for 2.1.0-rc1).

## 1.10.2 - 2026-11-17

- Security: reject oversized upload headers (backport for 1.x users).

## 2.0.1 - 2026-11-03

- Fix crash when the config file is empty.

## 2.0.0 - 2026-10-20

- New plugin API. See the migration guide.

## 1.10.1 - 2026-09-08

- Fix timezone in exported reports.

## 1.10.0 - 2026-08-11

- Export reports as CSV.

## 1.9.1 - 2026-06-30

- Fix memory leak in the file watcher.

## 1.9.0 - 2026-06-02

- Dark mode.
EOF

cat > relnotes/parse.py <<'EOF'
"""Release headings from CHANGELOG.md."""

import re
from collections import namedtuple
from datetime import date

Release = namedtuple("Release", "version released")

HEADING = re.compile(r"^## (\d+\.\d+\.\d+) - (\d{4}-\d{2}-\d{2})$")


def parse_releases(text):
    """Every "## X.Y.Z - YYYY-MM-DD" heading, in file order.

    "## Unreleased" is skipped. Any other "## " heading is an error, so a typo
    in the changelog breaks the docs build instead of silently dropping a release.
    """
    releases = []
    for n, line in enumerate(text.splitlines(), 1):
        if not line.startswith("## ") or line == "## Unreleased":
            continue
        m = HEADING.match(line)
        if not m:
            raise ValueError(f"CHANGELOG.md line {n}: bad release heading {line!r}")
        releases.append(Release(m.group(1), date.fromisoformat(m.group(2))))
    return releases
EOF

cat > relnotes/downloads.py <<'EOF'
"""The release list on the downloads page."""

import json
import logging

from relnotes.parse import parse_releases

log = logging.getLogger(__name__)


def latest_releases(changelog, count=5):
    """The `count` newest releases, newest first."""
    releases = parse_releases(changelog)
    releases.sort(key=_sort_key, reverse=True)
    return releases[:count]


def _sort_key(release):
    return release.released


def download_counts(path):
    """Downloads per version, from the stats file the CDN job exports every night.

    That job belongs to another team and runs on its own schedule, so the file can be
    missing or cut off half way. A bad file means a page without counts, not a failed
    build.
    """
    try:
        with open(path) as f:
            data = json.load(f)
    except (OSError, ValueError) as e:
        log.warning("no download counts from %s: %s", path, e)
        return {}
    counts = {}
    for version, n in data.get("downloads", {}).items():
        if isinstance(n, int):
            counts[version] = n
    return counts


def render(releases, counts):
    lines = ["Downloads", ""]
    for r in releases:
        line = f"  {r.version:<8}  {r.released:%d %b %Y}"
        if r.version in counts:
            line += f"  {counts[r.version]:>9,} downloads"
        lines.append(line)
    return "\n".join(lines)
EOF

cat > relnotes/build.py <<'EOF'
"""python3 -m relnotes.build [CHANGELOG.md [downloads.json]] -- prints the downloads page."""

import logging
import sys
from pathlib import Path

from relnotes.downloads import download_counts, latest_releases, render

if __name__ == "__main__":
    logging.basicConfig(format="%(levelname)s %(name)s: %(message)s")
    changelog = Path(sys.argv[1] if len(sys.argv) > 1 else "CHANGELOG.md")
    stats = sys.argv[2] if len(sys.argv) > 2 else "downloads.json"
    print(render(latest_releases(changelog.read_text()), download_counts(stats)))
EOF

cat > tests/test_parse.py <<'EOF'
import unittest
from datetime import date

from relnotes.parse import Release, parse_releases

CHANGELOG = """# Changelog

## Unreleased

- Work in progress.

## 1.2.0 - 2026-03-01

- Added things.

## 1.1.0 - 2026-01-15
"""


class ParseTest(unittest.TestCase):

    def test_reads_headings_and_skips_unreleased(self):
        self.assertEqual(parse_releases(CHANGELOG), [
            Release("1.2.0", date(2026, 3, 1)),
            Release("1.1.0", date(2026, 1, 15)),
        ])

    def test_rejects_other_headings(self):
        for heading in ["## 1.3.0-rc1 - 2026-04-01", "## v1.3.0 - 2026-04-01", "## 1.3 - 2026-04-01"]:
            with self.assertRaises(ValueError):
                parse_releases(heading + "\n")


if __name__ == "__main__":
    unittest.main()
EOF

cat > tests/test_downloads.py <<'EOF'
import json
import os
import tempfile
import unittest
from datetime import date

from relnotes.downloads import download_counts, latest_releases, render
from relnotes.parse import Release

CHANGELOG = "\n\n".join(f"## 1.{minor}.0 - 2026-{minor:02d}-01" for minor in range(1, 8))


class LatestReleasesTest(unittest.TestCase):

    def test_newest_first(self):
        versions = [r.version for r in latest_releases(CHANGELOG)]
        self.assertEqual(versions, ["1.7.0", "1.6.0", "1.5.0", "1.4.0", "1.3.0"])

    def test_count(self):
        self.assertEqual(len(latest_releases(CHANGELOG, count=2)), 2)


class DownloadCountsTest(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = os.path.join(self.tmp.name, "downloads.json")

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, text):
        with open(self.path, "w") as f:
            f.write(text)

    def test_reads_counts(self):
        self.write(json.dumps({"downloads": {"2.0.1": 1520, "2.0.0": 8790}}))
        self.assertEqual(download_counts(self.path), {"2.0.1": 1520, "2.0.0": 8790})

    def test_missing_file_means_no_counts(self):
        with self.assertLogs("relnotes.downloads", "WARNING"):
            self.assertEqual(download_counts(self.path), {})

    def test_cut_off_file_means_no_counts(self):
        self.write('{"downloads": {"2.0.1": 15')
        with self.assertLogs("relnotes.downloads", "WARNING"):
            self.assertEqual(download_counts(self.path), {})

    def test_skips_counts_that_are_not_numbers(self):
        self.write(json.dumps({"downloads": {"2.0.1": "n/a", "2.0.0": 8790}}))
        self.assertEqual(download_counts(self.path), {"2.0.0": 8790})


class RenderTest(unittest.TestCase):

    def test_render(self):
        releases = [Release("2.0.1", date(2026, 11, 3)), Release("2.0.0", date(2026, 10, 20))]
        self.assertEqual(render(releases, {"2.0.1": 1520}).splitlines(), [
            "Downloads",
            "",
            "  2.0.1     03 Nov 2026      1,520 downloads",
            "  2.0.0     20 Oct 2026",
        ])


if __name__ == "__main__":
    unittest.main()
EOF

git init -q && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
