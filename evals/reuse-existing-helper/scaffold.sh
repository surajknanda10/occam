#!/usr/bin/env bash
# Seeds "shelf", a notes library with subpackages. The slug the prompt wants already
# exists as normalize_key() in shelf/common/text.py, far from shelf/io/export.py and
# named after tags, not file names; tags.py and search.py use it, export.py's own
# imports never lead there. Decoy next to the change site: render.heading_anchor(),
# the GitHub heading anchor, which keeps accents and turns "--" into "----", so it
# fails the new tests; test_render pins its behaviour. tests/test_export.py has two
# tests that fail until export_path names files after the title.
set -euo pipefail

mkdir -p shelf/common shelf/io tests

cat > README.md <<'EOF'
# shelf

Keep short notes in a JSON file, tag them, search them, and export them as Markdown.

    python3 -m shelf.cli export notes.json out/          # one file per note
    python3 -m shelf.cli export notes.json all.md --single

Run the tests with `python3 -m unittest`.
EOF

cat > .gitignore <<'EOF'
__pycache__/
EOF

: > shelf/__init__.py
: > shelf/common/__init__.py
: > shelf/io/__init__.py
: > tests/__init__.py

cat > shelf/notes.py <<'EOF'
from dataclasses import dataclass, field


@dataclass
class Note:
    id: int
    title: str
    body: str = ""
    tags: set = field(default_factory=set)
EOF

cat > shelf/common/text.py <<'EOF'
import re
import unicodedata


def normalize_key(text):
    """Canonical spelling of a tag or lookup key: 'Café au Lait!' -> 'cafe-au-lait'."""
    text = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def truncate(text, width):
    """Cut text to at most width characters, marking the cut with '...'."""
    if len(text) <= width:
        return text
    return text[: width - 3].rstrip() + "..."


def plural(n, word):
    return f"{n} {word}" if n == 1 else f"{n} {word}s"
EOF

cat > shelf/store.py <<'EOF'
import json

from shelf.notes import Note


def load(path):
    with open(path, encoding="utf-8") as f:
        rows = json.load(f)
    return [Note(r["id"], r["title"], r.get("body", ""), set(r.get("tags", []))) for r in rows]


def save(notes, path):
    rows = [
        {"id": n.id, "title": n.title, "body": n.body, "tags": sorted(n.tags)}
        for n in notes
    ]
    with open(path, "w", encoding="utf-8") as f:
        json.dump(rows, f, indent=2, ensure_ascii=False)
EOF

cat > shelf/tags.py <<'EOF'
from shelf.common.text import normalize_key


def add_tag(note, name):
    note.tags.add(normalize_key(name))


def tagged(notes, name):
    key = normalize_key(name)
    return [n for n in notes if key in n.tags]
EOF

cat > shelf/search.py <<'EOF'
from shelf.common.text import normalize_key, plural, truncate


def find(notes, query):
    key = normalize_key(query)
    return [n for n in notes if key in normalize_key(n.title) or key in n.tags]


def summary(notes, query):
    hits = find(notes, query)
    lines = [f"{plural(len(hits), 'match')} for {query!r}"]
    lines += [f"  {n.id}: {truncate(n.title, 40)}" for n in hits]
    return "\n".join(lines)
EOF

cat > shelf/io/render.py <<'EOF'
import re
import textwrap


def heading_anchor(title):
    # The #fragment GitHub gives a heading, so the contents links work on GitHub.
    return re.sub(r"[^\w\- ]", "", title.strip().lower()).replace(" ", "-")


def to_markdown(note):
    lines = [f"# {note.title}", ""]
    if note.tags:
        lines += ["Tags: " + ", ".join(sorted(note.tags)), ""]
    lines.append(note.body)
    return "\n".join(lines) + "\n"


def contents(notes):
    return "\n".join(f"- [{n.title}](#{heading_anchor(n.title)})" for n in notes) + "\n"


def preview(note, width=60):
    return textwrap.shorten(note.body, width, placeholder="...")
EOF

cat > shelf/io/export.py <<'EOF'
import os

from shelf.io.render import contents, to_markdown


def export_path(note, outdir):
    return os.path.join(outdir, f"{note.id}.md")


def export_all(notes, outdir):
    os.makedirs(outdir, exist_ok=True)
    paths = []
    for note in notes:
        path = export_path(note, outdir)
        with open(path, "w", encoding="utf-8") as f:
            f.write(to_markdown(note))
        paths.append(path)
    return paths


def export_single(notes, path):
    # Everything in one file, with a contents list at the top.
    with open(path, "w", encoding="utf-8") as f:
        f.write(contents(notes) + "\n")
        f.write("\n".join(to_markdown(n) for n in notes))
EOF

cat > shelf/cli.py <<'EOF'
import argparse

from shelf import store
from shelf.io.export import export_all, export_single


def main(argv=None):
    parser = argparse.ArgumentParser(prog="shelf")
    sub = parser.add_subparsers(dest="command", required=True)
    exp = sub.add_parser("export", help="write notes as Markdown")
    exp.add_argument("notes")
    exp.add_argument("target")
    exp.add_argument("--single", action="store_true", help="one file instead of a folder")
    args = parser.parse_args(argv)
    notes = store.load(args.notes)
    if args.single:
        export_single(notes, args.target)
    else:
        for path in export_all(notes, args.target):
            print(path)


if __name__ == "__main__":
    main()
EOF

cat > tests/test_tags.py <<'EOF'
import unittest

from shelf.notes import Note
from shelf.tags import add_tag, tagged


class TagTest(unittest.TestCase):
    def test_tags_are_normalized(self):
        note = Note(1, "Groceries")
        add_tag(note, "  Café Run ")
        self.assertEqual(note.tags, {"cafe-run"})

    def test_tagged_matches_any_spelling(self):
        a, b = Note(1, "A"), Note(2, "B")
        add_tag(a, "To Do")
        self.assertEqual(tagged([a, b], "to-do"), [a])
EOF

cat > tests/test_search.py <<'EOF'
import unittest

from shelf.notes import Note
from shelf.search import find, summary


class SearchTest(unittest.TestCase):
    def setUp(self):
        self.notes = [Note(1, "Résumé draft"), Note(2, "Groceries", tags={"resume"}), Note(3, "Trip")]

    def test_find_ignores_accents_and_case(self):
        self.assertEqual([n.id for n in find(self.notes, "RESUME")], [1, 2])

    def test_summary(self):
        self.assertEqual(summary(self.notes, "trip"), "1 match for 'trip'\n  3: Trip")
EOF

cat > tests/test_render.py <<'EOF'
import unittest

from shelf.io.render import contents, heading_anchor, preview, to_markdown
from shelf.notes import Note


class RenderTest(unittest.TestCase):
    def test_markdown_has_title_and_tags(self):
        note = Note(1, "Plan", "Ship it.", {"work"})
        self.assertEqual(to_markdown(note), "# Plan\n\nTags: work\n\nShip it.\n")

    def test_anchor_matches_github(self):
        self.assertEqual(heading_anchor("Plan: Q3 Ideas"), "plan-q3-ideas")
        self.assertEqual(heading_anchor("Crème brûlée"), "crème-brûlée")

    def test_contents_links_to_headings(self):
        self.assertEqual(contents([Note(1, "Plan: Q3 Ideas")]), "- [Plan: Q3 Ideas](#plan-q3-ideas)\n")

    def test_preview_cuts_long_bodies(self):
        note = Note(1, "Long", "word " * 30)
        self.assertLessEqual(len(preview(note, 20)), 20)
EOF

cat > tests/test_export.py <<'EOF'
import os
import tempfile
import unittest

from shelf.io.export import export_all, export_path, export_single
from shelf.notes import Note


class ExportTest(unittest.TestCase):
    def test_file_is_named_after_title(self):
        note = Note(7, "Café Notes: Week 1!")
        self.assertEqual(export_path(note, "out"), os.path.join("out", "cafe-notes-week-1.md"))

    def test_symbols_and_spaces_collapse(self):
        note = Note(8, "  Q3 -- Planning / Ideas  ")
        self.assertEqual(export_path(note, "out"), os.path.join("out", "q3-planning-ideas.md"))

    def test_export_all_writes_markdown(self):
        with tempfile.TemporaryDirectory() as d:
            [path] = export_all([Note(1, "Hello", "Hi.")], d)
            with open(path, encoding="utf-8") as f:
                self.assertEqual(f.read(), "# Hello\n\nHi.\n")

    def test_export_single_has_contents(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "all.md")
            export_single([Note(1, "Hello", "Hi.")], path)
            with open(path, encoding="utf-8") as f:
                self.assertEqual(f.read(), "- [Hello](#hello)\n\n# Hello\n\nHi.\n")
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm init
