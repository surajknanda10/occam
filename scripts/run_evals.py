#!/usr/bin/env python3
"""Run the evals/ cases with a coding agent other than Claude Code.

For each case: build a fresh temp workspace with scaffold.sh, run the agent in it with the
prompt from prompt.md, then grade the files it leaves behind. Graders that need a model or
the agent's tool trace are counted as "not checked" and left out of the score.

    python3 scripts/run_evals.py --agent codex [--skill] [--case NAME] [--runs N]
    python3 scripts/run_evals.py --cmd 'my-agent --cwd {dir} {prompt}' --out results.json

The scaffold gets a minimal environment; the agent gets yours, so it can sign in.
Needs Python 3.13+, node (the grader patterns are JavaScript regexes), bash and git.
"""

import argparse
import json
import os
import re
import shlex
import shutil
import signal
import subprocess
import tempfile
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parent.parent
EVALS = ROOT / "evals"
SKILL = ROOT / "skills" / "occam"

# Run against the real tool: codex and copilot. Not grok: check its flags against your version.
PRESETS = {
    "codex": ["codex", "exec", "--ignore-user-config", "--ephemeral", "--sandbox", "workspace-write",
              "--skip-git-repo-check", "-C", "{dir}", "{prompt}"],
    # docs.github.com: Copilot CLI programmatic reference.
    "copilot": ["copilot", "-p", "{prompt}", "-s", "--allow-tool=write, shell", "--no-ask-user",
                "--no-auto-update"],
    # docs.grok.com: build/cli/headless-scripting and build/features/sandbox.
    "grok": ["grok", "--no-auto-update", "-p", "{prompt}", "--cwd", "{dir}", "--output-format", "plain",
             "--always-approve", "--sandbox", "workspace"],
}

# Frontmatter keys per grader type, besides "type" and "weight".
KEYS = {
    "regex": {"target", "pattern", "flags", "match"},
    "file_exists": {"path", "exists"},
    "llm": {"focus"},
    "tool_used": {"tool", "input_match", "min", "max", "arm"},
    "tool_order": {"before", "after"},
}

COUNT_JS = ("const [p, f, t] = JSON.parse(require('fs').readFileSync(0, 'utf8'));"
            "console.log((t.match(new RegExp(p, f + 'g')) || []).length)")

ROW = "{:<28}{:<10}{:<13}{:<7}{}"


def split_frontmatter(text):
    """(frontmatter, stripped body) of a markdown file."""
    m = re.fullmatch(r"---\n(.*?)\n---(?:\n|$)(.*)", text, re.S)
    if not m:
        raise ValueError("no frontmatter")
    return m[1], m[2].strip()


def scalar(value):
    """One frontmatter value, in only the shapes the grader files use; None if unrecognised."""
    if m := re.fullmatch(r"'((?:[^']|'')*)'", value):
        return m[1].replace("''", "'")
    if m := re.fullmatch(r'"([^"\\]*)"', value):
        return m[1]
    if m := re.fullmatch(r"\{ source: file, path: ([\w./-]+) \}", value):
        return {"source": "file", "path": m[1]}
    if value in ("true", "false"):
        return value == "true"
    if value.isdigit():
        return int(value)
    if re.fullmatch(r"[A-Za-z_]\w*", value):
        return value
    return None


def parse_grader(path):
    def need(ok, what):
        if not ok:
            raise ValueError(f"{path}: unrecognised {what}")

    head, body = split_frontmatter(path.read_text())
    meta, block = {}, None
    for line in head.split("\n"):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        m = re.fullmatch(r"(  )?(\w+):(?: +(\S.*?))? *", line)
        need(m, f"line {line!r}")
        indent, key, raw = m.groups()
        if not indent:
            block = None
        into = block if indent else meta
        need(into is not None and key not in into and not (indent and raw is None), f"line {line!r}")
        if raw is None:
            into[key] = block = {}
        else:
            into[key] = scalar(raw)
            need(into[key] is not None, f"value {raw!r}")

    kind = meta.get("type")
    need(kind in KEYS and not set(meta) - KEYS[kind] - {"type", "weight"}, f"type or keys {sorted(meta)}")
    need(type(meta.setdefault("weight", 1)) is int, "weight")
    if kind == "regex":
        if body:
            need("pattern" not in meta, "pattern given twice")
            meta["pattern"] = body
        need(isinstance(meta.get("pattern"), str), "pattern")
        target = meta.get("target")
        need(target in ("last_message", "files", "trace")
             or isinstance(target, dict) and set(target) == {"source", "path"} and target["source"] == "file",
             f"target {target!r}")
        need(re.fullmatch(r"contains|not_contains|count:\d+", str(meta.setdefault("match", "contains"))), "match")
    if kind == "file_exists":
        need(isinstance(meta.get("path"), str) and type(meta.setdefault("exists", True)) is bool,
             "path or exists")
    return {"name": path.stem, **meta}


def count_matches(pattern, flags, text):
    run = subprocess.run(["node", "-e", COUNT_JS], input=json.dumps([pattern, flags, text]),
                         capture_output=True, text=True, timeout=60)
    if run.returncode:
        raise RuntimeError(f"node could not evaluate {pattern!r}:\n{run.stderr}")
    return int(run.stdout)


def grade(grader, work, created, last_message):
    """True or False, or None when this runner cannot check the grader."""
    if grader["type"] == "file_exists":
        return any(PurePosixPath(f).full_match(grader["path"]) for f in created) == grader["exists"]
    if grader["type"] != "regex" or grader["target"] == "trace":
        return None
    target = grader["target"]
    if target == "files":
        text = "\n".join(created)
    elif target == "last_message":
        text = last_message
    else:
        path = work / target["path"]
        if not path.is_file():
            return False  # a deleted file must not pass a not_contains grader
        text = path.read_bytes().decode(errors="replace")
    found = count_matches(grader["pattern"], grader.get("flags", ""), text)
    if grader["match"].startswith("count:"):
        return found == int(grader["match"].removeprefix("count:"))
    return (found > 0) == (grader["match"] == "contains")


def snapshot(work):
    return {p.relative_to(work).as_posix() for p in work.rglob("*")
            if p.is_file() and ".git" not in p.relative_to(work).parts}


def run_agent(argv, cwd, timeout):
    """(status, stdout, stderr). A timeout or Ctrl-C kills the agent and its children."""
    proc = subprocess.Popen(argv, cwd=cwd, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True, errors="replace", start_new_session=True)
    try:
        out, err = proc.communicate(timeout=timeout)
        status = "ok" if proc.returncode == 0 else f"exit {proc.returncode}"
    except subprocess.TimeoutExpired:
        os.killpg(proc.pid, signal.SIGKILL)
        out, err = proc.communicate()
        status = "timeout"
    except KeyboardInterrupt:
        os.killpg(proc.pid, signal.SIGKILL)
        raise
    return status, out, err


def run_case(case, command, skill, timeout):
    prompt = split_frontmatter((case / "prompt.md").read_text())[1]
    # skill-fired asks whether Claude Code's Skill tool ran, so it says nothing about other agents.
    graders = [parse_grader(p) for p in sorted((case / "graders").glob("*.md")) if p.stem != "skill-fired"]
    with tempfile.TemporaryDirectory() as tmp:
        work, home, scratch = (Path(tmp).resolve() / name for name in ("work", "home", "tmp"))
        for directory in (work, home, scratch):
            directory.mkdir()
        env = {"PATH": os.environ["PATH"], "HOME": str(home), "TMPDIR": str(scratch)}
        subprocess.run(["bash", str(case / "scaffold.sh")], cwd=work, env=env, check=True)
        if skill:
            shutil.copytree(SKILL, work / ".agents" / "skills" / "occam")
        before = snapshot(work)
        argv = [a.replace("{dir}", str(work)).replace("{prompt}", prompt) for a in command]
        status, out, err = run_agent(argv, work, timeout)
        created = sorted(snapshot(work) - before)
        results = {g["name"]: grade(g, work, created, out.strip()) for g in graders}
    total = sum(g["weight"] for g in graders if results[g["name"]] is not None)
    passed = sum(g["weight"] for g in graders if results[g["name"]])
    return {"case": case.name, "agent_status": status, "score": passed / total if total else None,
            "graders": results, "created": created, "last_message": out.strip(), "stderr_tail": err[-2000:]}


def table_row(name, runs):
    results = [value for run in runs for value in run["graders"].values()]
    checked = [value for value in results if value is not None]
    scores = [run["score"] for run in runs if run["score"] is not None]
    failed = [run["agent_status"] for run in runs if run["agent_status"] != "ok"]
    return ROW.format(name, f"{sum(checked)}/{len(checked)}", (len(results) - len(checked)) // len(runs),
                      f"{sum(scores) / len(scores):.2f}" if scores else "-", ", ".join(failed) or "ok")


def main(argv=None):
    cases = sorted(p.parent.name for p in EVALS.glob("*/prompt.md"))
    parser = argparse.ArgumentParser(description="Run the evals with another coding agent.")
    who = parser.add_mutually_exclusive_group(required=True)
    who.add_argument("--agent", choices=PRESETS)
    who.add_argument("--cmd", help="command template; {prompt} and {dir} are filled in, no shell is used")
    parser.add_argument("--case", choices=cases, metavar="NAME", help="run only this case")
    parser.add_argument("--skill", action="store_true",
                        help="copy skills/occam to .agents/skills/ in the workspace (without it: baseline); "
                             "Grok's docs do not list that folder for project skills")
    parser.add_argument("--runs", type=int, default=1, help="runs per case (default 1)")
    parser.add_argument("--timeout", type=int, default=600, help="seconds per agent run (default 600)")
    parser.add_argument("--out", type=Path, help="write the results to this JSON file")
    parser.add_argument("--version-cmd", help="command that prints the agent's version")
    args = parser.parse_args(argv)
    command = PRESETS[args.agent] if args.agent else shlex.split(args.cmd)

    report = {"tool": args.agent or command[0], "version": None, "command": command,
              "skill": args.skill, "runs": []}
    if args.version_cmd:
        version = subprocess.run(shlex.split(args.version_cmd), capture_output=True, text=True, check=True)
        report["version"] = (version.stdout or version.stderr).strip()
        print(f"{report['tool']}: {report['version']}")
    print(ROW.format("case", "passed", "not checked", "score", "agent"))
    for name in [args.case] if args.case else cases:
        runs = []
        for _ in range(args.runs):
            runs.append(run_case(EVALS / name, command, args.skill, args.timeout))
            report["runs"].append(runs[-1])
            if args.out:  # written after every run, so an interrupted suite keeps what finished
                args.out.write_text(json.dumps(report, indent=2) + "\n")
        print(table_row(name, runs), flush=True)
    return 1 if any(run["agent_status"] != "ok" for run in report["runs"]) else 0


if __name__ == "__main__":
    raise SystemExit(main())
