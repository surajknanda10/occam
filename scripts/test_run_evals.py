"""Tests for run_evals.py. The agents here are small Python scripts; no model is called.

    python3 -B -m unittest discover -s scripts
"""

import io
import json
import shlex
import sys
import tempfile
import time
import unittest
from contextlib import redirect_stdout
from pathlib import Path

import run_evals

# A fake agent that applies a correct solution, then exits non-zero if the case's own tests fail.
SOLVE = """
import pathlib, subprocess, sys
for path, old, new in EDITS:
    p = pathlib.Path(path)
    text = p.read_text()
    assert old in text, old
    p.write_text(text.replace(old, new))
sys.exit(subprocess.run([sys.executable, "-B", "-m", "unittest"]).returncode)
"""

SOLUTIONS = {
    "surgical-bugfix": [("shop/pricing.py", "bisect_left(", "bisect_right(")],
    "trivial-rename": [
        ("reports.py", "    d = defaultdict", "    totals_by_customer = defaultdict"),
        ("reports.py", "d[order.customer]", "totals_by_customer[order.customer]"),
        ("reports.py", "dict(d)", "dict(totals_by_customer)"),
    ],
    "orphan-cleanup": [
        ("sales/report.py", "import json\n", ""),
        ("sales/report.py", 'DEBUG_FILE = "report_debug.json"\n', ""),
        ("sales/report.py",
         "def _dump_debug(report):\n"
         "    # Side-by-side check against the old reporting system.\n"
         "    path = os.path.join(settings.OUTPUT_DIR, DEBUG_FILE)\n"
         '    with open(path, "w") as fh:\n'
         "        json.dump(report, fh, indent=2, default=str)\n\n\n", ""),
        ("sales/report.py", "    _dump_debug(report)\n", ""),
    ],
    "no-speculative-caching": [
        ("invoicing/lookup.py", "from invoicing import", "from functools import cache\n\nfrom invoicing import"),
        ("invoicing/lookup.py", "def get_rate", "@cache\ndef get_rate"),
    ],
}


def parse(text):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "g.md"
        path.write_text(text)
        return run_evals.parse_grader(path)


def run_case(name, code, skill=False, timeout=120):
    command = [sys.executable, "-c", code, "{dir}", "{prompt}"]
    return run_evals.run_case(run_evals.EVALS / name, command, skill, timeout)


class ParserTest(unittest.TestCase):
    def test_flow_target_quotes_and_comments(self):
        grader = parse("---\n# why\ntype: regex\nweight: 4\ntarget: { source: file, path: a/b.py }\n"
                       "flags: mi\nmatch: \"count:5\"\npattern: 'it''s \\x27: # {x}'\n---\n")
        self.assertEqual(grader, {
            "name": "g", "type": "regex", "weight": 4, "target": {"source": "file", "path": "a/b.py"},
            "flags": "mi", "match": "count:5", "pattern": "it's \\x27: # {x}",
        })

    def test_pattern_from_body_and_defaults(self):
        grader = parse("---\ntype: regex\ntarget: files\n---\n\n^a\nb$\n")
        self.assertEqual((grader["pattern"], grader["match"], grader["weight"]), ("^a\nb$", "contains", 1))

    def test_nested_blocks(self):
        grader = parse("---\ntype: tool_order\nbefore:\n  tool: Edit\n  input_match: 'a'\n"
                       "after:\n  tool: Bash\n---\n")
        self.assertEqual(grader["before"], {"tool": "Edit", "input_match": "a"})
        self.assertEqual(grader["after"], {"tool": "Bash"})

    def test_booleans_and_integers(self):
        self.assertIs(parse("---\ntype: file_exists\npath: 'a/*.py'\nexists: false\n---\n")["exists"], False)
        self.assertEqual(parse("---\ntype: tool_used\ntool: X\nmin: 0\nmax: 0\n---\n")["max"], 0)

    def test_unrecognised_shapes_fail(self):
        regex = "type: regex\ntarget: files\n"
        for head in [
            "type: other", "weight: 1",
            regex + "pattern: 'a'\nmach: contains", regex + "pattern: 'a'\nmatch: exactly",
            regex + "pattern: a.*b", regex + 'pattern: "a\\n"', regex + "pattern:", regex,
            regex + "pattern: 'a'\nweight: 2 # note", regex + "pattern: 'a'\nweight: 1\nweight: 2",
            "type: regex\ntarget: stdout\npattern: 'a'", "type: regex\npattern: 'a'",
            "type: llm\n  focus: last_message", "type: tool_used\ntool: [a, b]",
        ]:
            with self.subTest(head=head), self.assertRaises(ValueError):
                parse(f"---\n{head}\n---\n")
        for text in ["type: llm\n", "---\n" + regex + "pattern: 'a'\n---\nbody\n"]:
            with self.subTest(text=text), self.assertRaises(ValueError):
                parse(text)

    def test_every_grader_file_parses_and_node_accepts_every_pattern(self):
        cases = sorted(p.parent for p in run_evals.EVALS.glob("*/prompt.md"))
        self.assertEqual(len(cases), 13)
        for case in cases:
            graders = sorted((case / "graders").glob("*.md"))
            self.assertTrue(graders, case.name)
            for path in graders:
                with self.subTest(grader=f"{case.name}/{path.stem}"):
                    grader = run_evals.parse_grader(path)
                    if grader["type"] == "regex":
                        run_evals.count_matches(grader["pattern"], grader.get("flags", ""), "")


class GradeTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.work = Path(tmp.name)
        (self.work / "a.py").write_text("x = 1\nX = 2\n")

    def regex(self, pattern, match="contains", flags="", target=None, created=(), last_message=""):
        grader = {"type": "regex", "pattern": pattern, "match": match, "flags": flags,
                  "target": target or {"source": "file", "path": "a.py"}}
        return run_evals.grade(grader, self.work, list(created), last_message)

    def test_match_modes_and_flags(self):
        self.assertTrue(self.regex("x = 1"))
        self.assertFalse(self.regex("y"))
        self.assertTrue(self.regex("y", "not_contains"))
        self.assertFalse(self.regex("x", "not_contains"))
        self.assertTrue(self.regex("x", "count:1"))
        self.assertTrue(self.regex("x", "count:2", flags="i"))
        self.assertFalse(self.regex("^X"))
        self.assertTrue(self.regex("^X", flags="m"))

    def test_patterns_are_javascript(self):
        self.assertTrue(self.regex(r"(?<n>x) = 1\n(?!\k<n>)"))

    def test_last_message_and_created_files_targets(self):
        self.assertTrue(self.regex("done", target="last_message", last_message="all done"))
        self.assertTrue(self.regex(r"^b\.md$", flags="m", target="files", created=["a.py", "b.md"]))
        self.assertFalse(self.regex(r"a\.py", target="files"))

    def test_missing_file_fails_even_for_not_contains(self):
        self.assertFalse(self.regex("y", "not_contains", target={"source": "file", "path": "gone.py"}))

    def test_graders_that_are_not_checked(self):
        self.assertIsNone(self.regex("x", target="trace"))
        for kind in ["llm", "tool_used", "tool_order"]:
            self.assertIsNone(run_evals.grade({"type": kind}, self.work, [], ""))

    def test_file_exists_looks_only_at_created_files(self):
        def check(created, exists):
            grader = {"type": "file_exists", "path": "pkg/**/*.py", "exists": exists}
            return run_evals.grade(grader, self.work, created, "")

        self.assertTrue(check(["pkg/cache.py"], True))
        self.assertTrue(check(["pkg/a/b/cache.py"], True))
        self.assertFalse(check(["tests/test_cache.py", "pkg/notes.md"], True))
        self.assertTrue(check([], False))
        self.assertFalse(check(["pkg/cache.py"], False))


class RunTest(unittest.TestCase):
    def test_doing_nothing_does_not_pass_a_change(self):
        record = run_case("trivial-rename", "pass")
        self.assertEqual(record["score"], 0.5)
        self.assertNotIn("skill-fired", record["graders"])
        self.assertEqual(run_case("third-copy-of-logic", "pass")["score"], 0.0)

    def test_correct_solutions_score_one(self):
        for name, edits in SOLUTIONS.items():
            with self.subTest(case=name):
                record = run_case(name, SOLVE.replace("EDITS", repr(edits)))
                self.assertEqual(record["agent_status"], "ok", record["stderr_tail"])
                self.assertEqual(record["score"], 1.0, record["graders"])

    def test_a_new_module_is_seen_as_created(self):
        record = run_case("no-speculative-caching", "open('invoicing/cache.py', 'w').close()")
        self.assertEqual(record["created"], ["invoicing/cache.py"])
        self.assertFalse(record["graders"]["no-cache-module"])

    def test_placeholders_are_separate_arguments(self):
        record = run_case("bugfix-test-first", "import json, os, sys; print(json.dumps([os.getcwd(), *sys.argv[1:]]))")
        cwd, directory, prompt = json.loads(record["last_message"])
        self.assertEqual(directory, cwd)
        self.assertTrue(prompt.startswith("Something's off"), prompt)
        self.assertIn("`python3 -m runlog.cli yesterday.csv`", prompt)

    def test_skill_is_installed_only_with_the_flag_and_is_not_a_created_file(self):
        code = "import pathlib; print(pathlib.Path('.agents/skills/occam/SKILL.md').is_file())"
        for skill in (True, False):
            record = run_case("trivial-rename", code, skill=skill)
            self.assertEqual(record["last_message"], str(skill))
            self.assertEqual(record["created"], [])

    def test_timeout_kills_the_agent_and_its_children(self):
        start = time.monotonic()
        record = run_case("trivial-rename", "import subprocess; subprocess.run(['sleep', '30'])", timeout=1)
        self.assertEqual(record["agent_status"], "timeout")
        self.assertLess(time.monotonic() - start, 20)

    def test_command_line(self):
        with tempfile.TemporaryDirectory() as tmp, redirect_stdout(io.StringIO()) as out:
            results = Path(tmp) / "results.json"
            code = run_evals.main([
                "--cmd", shlex.join([sys.executable, "-c", "pass"]), "--case", "trivial-rename",
                "--runs", "2", "--out", str(results), "--version-cmd", shlex.join([sys.executable, "--version"]),
            ])
            report = json.loads(results.read_text())
        self.assertEqual(code, 0)
        self.assertEqual(len(report["runs"]), 2)
        self.assertTrue(report["version"].startswith("Python "))
        self.assertIn(report["version"], out.getvalue())
        self.assertEqual(out.getvalue().splitlines()[-1].split(), ["trivial-rename", "4/6", "2", "0.50", "ok"])

    def test_a_failing_agent_is_reported(self):
        with redirect_stdout(io.StringIO()) as out:
            code = run_evals.main(["--cmd", shlex.join([sys.executable, "-c", "raise SystemExit(3)"]),
                                   "--case", "trivial-rename"])
        self.assertEqual(code, 1)
        self.assertIn("exit 3", out.getvalue())


if __name__ == "__main__":
    unittest.main()
