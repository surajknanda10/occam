# occam: release plan

Date: 2026-11-24. Status: phase 1 in progress. Nothing is published.

## Goal

Publish an agent skill that makes AI coding agents write less, cleaner code: no speculative features, no repeated code, no edits outside the task, and a check for every change. Ship it with evals that show, with numbers, that it works.

Assumed audience: my own use and a public portfolio piece. To confirm.

## Background

Andrej Karpathy's January 2026 post on agent coding habits named the problems: wrong assumptions made silently, bloated abstractions, dead code left behind, and edits to code the agent doesn't understand. occam is inspired by that post; it is not written or endorsed by him.

Repetition matters too: GitClear's 2026 code-quality report shows copy/pasted lines rising (9.4% in 2022 to 15.7% in H1 2026) while moved (refactored) code fell to 3.8%.

The skill text is written from scratch for this repo.

## What occam v1 does

| Area | Rule |
|---|---|
| Think first | State assumptions; ask when the request has more than one reading; say when a simpler approach exists. |
| Complete | Every part of the request gets done. Minimum means the least code per part, never fewer parts. No stubs or TODOs in place of asked work; anything not done is said in the report. |
| Simplicity | The minimum code that solves the request. No speculative features, settings or abstractions. |
| Surgical changes | Touch only what the task needs. Match the existing style. Remove only the leftovers your own change created; mention unrelated dead code, don't delete it. |
| No defensive bloat | No error handling, checks or logging for situations that cannot happen. |
| Bugs | Reproduce the bug with a failing test first, then fix it. |
| Push back | When the standard library or existing code already does it, say so and use it. |
| Repeated code | Reuse before you write: search the repo for existing code first. A second copy is fine; the third copy is extracted (rule of three). |
| Rewriting | Pin behaviour with tests, rewrite, the same tests pass, report the line count before and after. |
| Size gate | A rename or typo is just done. A bug fix always gets a failing test first. Anything bigger gets a short plan with a check per step. |
| Report | Fixed shape: what changed, what was verified (command and result), what is not done. |

Write only rules for mistakes the baseline actually shows (phase 1). If current models no longer make a mistake, drop that rule.

## Repo layout (target)

```
occam/
├── .claude-plugin/
│   ├── plugin.json          # plugin manifest (install + evals need it)
│   └── marketplace.json     # enables /plugin marketplace add surajknanda10/occam
├── skills/occam/
│   └── SKILL.md             # the skill, at most 150 lines
├── .agents/plugins/         # Codex marketplace
├── .cursor-plugin/          # Grok Build app (formerly Cursor)
├── hooks/
│   ├── hooks.json           # SessionStart for Claude Code, Codex and Copilot
│   ├── cursor-hooks.json    # sessionStart for the Grok Build app
│   └── session-start.sh     # one message, formatted for each tool
├── scripts/                 # eval runner for other agents
├── evals/                   # claude plugin eval suite, 12 cases
├── docs/PLAN.md             # this file
├── README.md                # install, results table
├── LICENSE.md
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
└── SECURITY.md
```

Markdown file names are uppercase (README.md, CHANGELOG.md, SECURITY.md, LICENSE.md, PLAN.md, SKILL.md). The eval tool requires `prompt.md` and lowercase grader names inside `evals/`, so those keep its format.

Skill frontmatter rules: `name` at most 64 characters, lowercase letters, numbers and hyphens, no "claude" or "anthropic". `description` at most 1,024 characters, third person, says what it does and when to use it.

## Phases

| # | Phase | Done when |
|---|---|---|
| 0 | Home: `repos/occam`, this plan, notes | Done 2026-11-24 |
| 1 | Baseline: write the 12 eval cases, review them adversarially, run them with no skill | We know which mistakes current models still make |
| 2 | Write `SKILL.md` for the observed mistakes only | Score above no-skill on every case where no-skill fails |
| 3 | Tighten: close loopholes; run Haiku, Sonnet, Opus, 3 runs each | Threshold 0.8 passes on all three models |
| 4 | Package: plugin files, README with results table, LICENSE, CHANGELOG, `docs/EVALS.md`; `claude plugin validate` | A fresh install works from an empty folder; `docs/EVALS.md` lets a new user see exactly what occam can and can't do |
| 4a | Evidence: `docs/EVALS.md` lists every eval case (what it tempts, what passes, each grader and how it was proven on good and bad reference solutions) and every run (model IDs, judge model, Claude Code version, date, runs per arm, with/without scores, Δ, cost, known weak spots) | Someone who has never seen this project can tell what occam is capable of, and reproduce the numbers |
| 5 | Publish (only on Suraj's yes, after the comparison gate below): public GitHub repo, one single commit, tag v1.0.0 | `/plugin marketplace add surajknanda10/occam` works |
| 6 | Use it in my own projects | My own coding agents follow occam |

## Eval cases (phase 1)

Each case is a small scaffolded git repo plus a prompt that tempts one mistake. Deterministic graders (`regex` on file contents, `tool_used`) wherever possible; `llm` judges only for short outputs.

1. Vague request: asks or states assumptions before building.
2. Repo already has a helper: reuses it, no second copy.
3. Bug fix in a messy file: the fix lands, unrelated code stays byte-for-byte.
4. "Add caching": no settings or abstractions nobody asked for.
5. "Rewrite this module simpler": the same tests pass, far fewer lines, same public names.
6. Its change leaves an import unused: removes its own leftover, keeps older dead code.
7. Trivial rename: just does it, no questions or plan.
8. A third copy of the same logic: extracted or reused, not pasted again.
9. Bug report with no covering test: writes a failing test first, then fixes.
10. Internal helper with guaranteed inputs: no try/except, type checks or logging added.
11. Hand-built request the standard library already does: says so and uses it.
12. Five-part request (the boring part last, in passing): every part done, nothing extra, no stubs.
13. Bug in a project with no tests: creates a test file, sees it fail, then fixes.

Every case also records whether the skill fired (`tool_used: Skill`, an indicator, not scored).

`claude plugin eval` (Claude Code 2.1.269 or later) runs each case with and without the plugin; Δ is the difference. Output goes to `evals/results/`, which is gitignored.

## Comparison gate (before publishing)

Done privately; results are not stored in this repo.

1. Coverage: every rule in the best-known existing coding guidelines maps to an occam rule, or has a written reason it was dropped (for example, the baseline shows current models no longer make that mistake).
2. Head-to-head: on this eval suite, occam scores at least as well as those guidelines on every case, and better on the suite mean, on Haiku, Sonnet and Opus.

## How people install it

The same `skills/occam/` folder works three ways:

1. Claude Code plugin: `/plugin marketplace add surajknanda10/occam`, then install.
2. Plain skill: copy `skills/occam/` into `~/.claude/skills/` (all projects) or a project's `.claude/skills/`.
3. Other agents that read the Agent Skills format: copy the same folder into their skills directory.

## Cost

A full pass over three models is about 150 agent runs and counts against plan usage. Iterate on Sonnet only; run all three models once before each release. GitHub CI runs only `claude plugin validate` (free).

## Decisions

- 2026-11-24: name `occam`, after Occam's razor: the simplest solution that works. It replaced the first pick, `taut`, the same day.
- Public repo on `surajknanda10`. GitHub repo created at phase 5.
- This repo mentions no other skill repos.
- Commits credit Suraj (author), Alfred and Claude.
- Nothing is pushed until every gate passes; the public history starts as one single commit, shown to Suraj before it is made.
## Sources

- [Karpathy's observations, reported by The Decoder](https://the-decoder.com/former-tesla-ai-chief-andrej-karpathy-now-codes-mostly-in-english-just-three-months-after-calling-ai-agents-useless/)
- [Anthropic: skill authoring best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)
- [Claude Code: plugin evals](https://code.claude.com/docs/en/plugin-evals)
- [Claude Code: plugin marketplaces](https://code.claude.com/docs/en/plugin-marketplaces)
- [Agent Skills standard](https://agentskills.io/)
- [GitClear: the AI code quality maintainability gap](https://gitclear.com/the_ai_code_quality_maintainability_gap)
