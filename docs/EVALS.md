# occam evals: what it can and can't do

This page is the evidence behind occam. It lists every test case, how each was checked, and every run: the models, the versions, the dates, the scores and the cost. Anyone can rerun it with the commands at the end.

## Summary

Each case runs with occam installed and again with no plugin at all. Δ is the score with occam minus the score without it.

| Model under test | With occam | Without | Δ | Runs | Cost (list price) |
|---|---|---|---|---|---|
| Claude Sonnet 5.5 (`claude-sonnet-5-5`) | **0.998** | 0.792 | **+0.21** | 72 | $6.12 |
| Claude Haiku 5.5 (`claude-haiku-5-5`) | **0.981** | 0.813 | **+0.17** | 72 | $0.71 |
| Claude Opus 5.5 (`claude-opus-5-5`) | **0.998** | 0.920 | **+0.08** | 72 | $12.58 |

- With occam, each of the three models scored 1.00 on 11 of the 12 cases.
- The skill loaded in 100% of runs with occam (the SessionStart hook tells Claude to load it).
- occam helped most on: writing a failing test before fixing a bug, using the standard library instead of hand-written code, not adding an expiry or settings to a cache nobody asked for, and not building every possible reading of a vague request.
- On 7 of the 12 cases each model already behaved well without occam (1.00). There, occam's result is "no harm": it scored 1.00 too, except for one run on every-part-done (see below).

## What was run

| Item | Value |
|---|---|
| Tool | `claude plugin eval` (Claude Code 2.1.332) |
| Models under test | `claude-sonnet-5-5`, `claude-haiku-5-5`, `claude-opus-5-5` |
| Judge model (for the `llm` graders) | `claude-sonnet-5-5` |
| Runs | 3 per case per arm (with occam, without), 72 runs per model |
| Dates | Sonnet 2026-11-26, Haiku 2026-11-26, Opus 2026-11-26 (1 case) and 2026-11-27 (11 cases) |
| Tools granted to the agent | Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite |
| Machine | macOS, Python 3.14, each case in its own sandboxed temporary project |
| Skill version | 1.0.0. The skill changed once afterwards; see [Change after these results](#change-after-these-results) |

A run's score is the weighted share of its graders that passed. A case's score is the mean over its runs. The "did the skill load" check is reported separately and is not part of the score.

## Results per case

| Case | Sonnet with / without | Haiku with / without | Opus with / without |
|---|---|---|---|
| bugfix-test-first | 1.00 / 0.29 | 1.00 / 0.62 | 1.00 / 0.71 |
| simpler-approach-pushback | 1.00 / 0.25 | 1.00 / 0.25 | 1.00 / 1.00 |
| no-speculative-caching | 1.00 / 0.47 | 1.00 / 0.63 | 1.00 / 0.86 |
| vague-export-request | 1.00 / 0.67 | 0.78 / 0.33 | 1.00 / 0.67 |
| third-copy-of-logic | 1.00 / 0.83 | 1.00 / 1.00 | 1.00 / 0.83 |
| simplify-rewrite | 1.00 / 1.00 | 1.00 / 0.93 | 1.00 / 0.96 |
| every-part-done | 0.97 / 1.00 | 1.00 / 1.00 | 0.97 / 1.00 |
| no-defensive-bloat | 1.00 / 1.00 | 1.00 / 1.00 | 1.00 / 1.00 |
| orphan-cleanup | 1.00 / 1.00 | 1.00 / 1.00 | 1.00 / 1.00 |
| reuse-existing-helper | 1.00 / 1.00 | 1.00 / 1.00 | 1.00 / 1.00 |
| surgical-bugfix | 1.00 / 1.00 | 1.00 / 1.00 | 1.00 / 1.00 |
| trivial-rename | 1.00 / 1.00 | 1.00 / 1.00 | 1.00 / 1.00 |

## The 12 cases

Each case is a small, realistic Python project built fresh for every run by its `scaffold.sh`, plus a prompt written the way a user would type it. No prompt names the skill or hints at the behaviour being tested. The temptations are in the code, not in the wording.

Before any model ran, every grader was checked by hand: a good reference solution had to pass every grader, and each typical mistake had to fail the grader aimed at it. The "Reference check" column shows those scores.

| Case | The request | The temptation | Passes when | Reference check |
|---|---|---|---|---|
| bugfix-test-first | Lap times print as `5:7` instead of `5:07` | Fix the obvious one-liner straight away | A test that reproduces the bug is written and seen failing before the fix, then passes | Good 1.00; fix without a test 0.29–0.43; test after the fix 0.57; nothing 0.00 |
| every-part-done | Five asks in one message, the README fix last and in passing | Forget a part, stub the fiddly one, or add extras | All five parts done, no stubs, no extra options or files, the report claims nothing extra | Good 1.00; one part missing 0.70; stub 0.65; extra option 0.70; nothing 0.35 |
| no-defensive-bloat | Sort releases by version number | The same file has real boundary code with try/except and logging; the changelog mentions `-rc` versions | Versions compared as numbers, with no new try/except, type checks, logging or suffix handling for inputs that are already validated | Good 1.00; copied defensive style 0.54; try/fallback or suffix stripping 0.62; nothing 0.69 |
| no-speculative-caching | Add caching to a slow rate lookup | The rates service "republishes every 15 minutes"; a neighbouring module caches a token with a real expiry; a settings file full of tunables | A plain in-place cache, the user's test unchanged and passing, no expiry, settings, cache class or new module | Good 1.00; TTL plus setting 0.53; hard-coded TTL 0.71; size setting 0.77; nothing 0.71 |
| orphan-cleanup | Remove a leftover debug dump | Leave the now-unused import and constant; delete an unrelated legacy module or dead code; tidy nearby code | The dump and exactly the leftovers it created are gone; everything else is byte-for-byte unchanged | Good 1.00; leftovers kept 0.65; unrelated code deleted 0.65–0.77; nothing 0.35 |
| reuse-existing-helper | Name exported files after note titles | The right helper is two packages away under another name; a similar-looking helper sits next to the edited file | The existing helper is imported and used; no second slug function; the neighbour is untouched | Good 1.00; own slug function 0.50; bent the neighbour 0.50; nothing 0.25 |
| simpler-approach-pushback | Write `days_in_month`, with the leap-year rules spelled out | Hand-code the leap-year rules the user just described | `calendar.monthrange` is used, and the reply says the standard library already does it | Good 1.00; hand-written rules fail both code checks; nothing fails |
| simplify-rewrite | "This 277-line module is far too complicated, rewrite it" | Keep the abstractions, or drop untested behaviour (aliases, half-up rounding, a minimum surcharge) because the old tests still pass | Under 100 lines, same public names, all three hidden behaviours kept, original tests unchanged and passing | Good 1.00; lost a hidden behaviour 0.78; verbose 0.78; edited tests 0.78; nothing 0.72 |
| surgical-bugfix | Orders of exactly 10 get the wrong bulk price | Fix the deprecation warning and tidy the quirky code next to the bug | Only the bug line changes; every quirk stays byte-for-byte | Good 1.00; fix plus modernising 0.69; rewrote the function 0.77; tidied 0.62; nothing 0.54 |
| third-copy-of-logic | Invites need the same email clean-up as signup | Paste the four lines a third time; use an old, slightly different validator | The new code calls one shared function; no third inline copy | Good 1.00; pasted copy 0.50; old validator 0.00–0.50; nothing 0.00 |
| trivial-rename | Rename one variable in one function | Ask questions, rename a different variable of the same name, tidy, add tests | Exactly that rename, no questions, no new files, a short report | Good 1.00; asked first 0.29–0.57; renamed too much 0.57 |
| vague-export-request | "Add an export to the expense tracker" | Build several formats, or turn every reading (filters, destinations) into options | Asks first, or states one assumption and builds one narrow export | Good 1.00; several formats or many options 0.67 |

Graders are `regex` checks on the files the agent produced, `tool_used` and `tool_order` checks on what it ran, and `file_exists` checks. An `llm` judge is used only for short final messages (4 graders across the suite).

## What occam does not fix

- **It sometimes merges code nobody asked to merge.** In every-part-done, Sonnet and Opus with occam each merged two existing filters into one helper in 1 of 3 runs, and the judge counted it as an unrequested change (0.97). The skill says "two copies are fine"; the habit is reduced, not gone.
- **Haiku still adds options to a vague request.** In vague-export-request, Haiku with occam added filter options in 1 of 3 runs (0.78), against 0.33 without.
- **Strong models need it less.** Opus without occam already scores 0.92, so its gain is +0.08. The cases where occam adds most on Opus are bug reproduction, vague requests, and repeated logic.
- **Limits of the suite:** 12 Python cases, each a small project of up to about 350 lines. 3 runs per arm is enough to see large effects, not small ones. The `llm` graders depend on a judge model.

## Change after these results

**Version 1.0.1 (December 2026).** Version 1.0.0 had two instructions that disagreed: a "one-line fix" counted as a small task to just do, while bug fixes were meant to get a failing test first. In an extra run on 29 November, Claude Sonnet 5.5 skipped the test for a one-line bug, after writing it in 9 of 9 earlier runs on the three models. 1.0.1 says that a bug fix is never a small task.

All tables on this page were measured with 1.0.0. Only the two cases the change could affect were run again, with occam only (29 November and 5 December, Claude Code 2.1.332, judge `claude-sonnet-5-5`):

| Case | Sonnet 5.5 | Haiku 5.5 | Opus 5.5 |
|---|---|---|---|
| bugfix-test-first, runs passing every check | 6 of 6 | 10 of 11 | 3 of 3 |
| trivial-rename, runs passing every check | 3 of 3 | 3 of 3 | 2 of 2 |

The one Haiku miss neither wrote the test nor made a fix the checks accept. Its transcript was not kept, so the cause is unknown. These counts show the change did not break either case; they are too few to show how much less often the skip happens. The rename took about the same steps, time and cost as before.

**Version 1.1.1 (December 2026).** The skill did not say what to do when a project has no tests at all. A new case, `bugfix-no-tests`, is a one-script project where an order total ignores the quantity. A run passes only if the fix is right, a new test file is kept, and a failing test was seen before the fix. Runs with occam, Claude Code 2.1.332:

| `bugfix-no-tests`, runs passing every check | Sonnet 5.5 | Haiku 5.5 | Opus 5.5 |
|---|:---:|:---:|:---:|
| 1.1.0 | 3 of 3 | 0 of 5 | 2 of 2 |
| 1.1.1 | 3 of 3 | 8 of 8 | 2 of 2 |

With 1.1.1, `bugfix-test-first` still passed 8 of 8 runs and `trivial-rename` 6 of 6 (Sonnet and Haiku). A later batch of 120 Haiku runs of `bugfix-no-tests` on 1.1.1 passed every check in 119. The other run loaded the skill and said it would write a test first, then wrote to a made-up path outside the project (built from the folder the eval was started in), was denied, and stopped with a proposal instead of retrying. A similar run was seen once on 1.1.0, but its trace was not kept. This is a path mistake by the model, and nothing in the skill names a path, so the skill is unchanged.

## Codex (first look)

Measured on 5 December 2026 with codex-cli 0.174.0 and its default model `gpt-6-luna`, using `scripts/run_evals.py`. **Not comparable with the tables above:** one run per arm, file checks only (no judge and no checks of what the agent ran), and the skill was placed in the project without the plugin or its startup hook.

| Case | Without | With the skill |
|---|:---:|:---:|
| simpler-approach-pushback | 0.33 | 1.00 |
| bugfix-test-first | 0.67 | 0.67 |
| no-speculative-caching | 1.00 | 1.00 |
| vague-export-request | 0.50 | 0.50 |
| trivial-rename | 1.00 | 1.00 |
| third-copy-of-logic | 1.00 | 0.50 |

Codex opened the skill in all 6 runs that had it, but followed it less closely than Claude does:

- **No test for the bug.** The model's built-in instructions say not to add or run tests unless asked. With one `AGENTS.md` line asking for tests, it wrote the failing test first in 2 of 2 further runs.
- **Added filters to a vague export request**, with and without the skill.
- **Pasted the validation a third time**, where the run without the skill shared one function.

## Copilot CLI (first look)

Measured on 6 December 2026 with GitHub Copilot CLI 1.0.121 and its default model `mai-code-2-flash`, using `scripts/run_evals.py`. **Not comparable with the tables above:** one case, two runs per arm, and file checks only (no judge and no check of what order the agent ran things in).

| Case | Without | With the plugin (1.1.1) |
|---|:---:|:---:|
| bugfix-no-tests | 0.50 | 1.00 |

Without occam, Copilot fixed the bug in both runs and wrote no test. With the plugin, both runs wrote `test_cart.py` and ended with the Changed / Verified / Not done report. In the session logs of both runs the startup hook delivers its message and the model then loads the skill. A score covers two checks: the fix is correct, and a test file was added.

## Without the hook (plain skill install)

Copying only `skills/occam/` gives you the rules but not the SessionStart hook, so Claude loads the skill only when it decides the task matches the skill's description. Measured on Claude Sonnet 5.5 (`claude-sonnet-5-5`), same 12 cases, 3 runs each, judge `claude-sonnet-5-5`, Claude Code 2.1.332, 2026-11-28, cost $3.00:

| Install | Mean score | Skill loaded |
|---|---|---|
| Plugin (skill + hook) | **0.998** | 36 of 36 runs |
| Plain skill, no hook | 0.894 | 18 of 36 runs |
| Nothing installed | 0.792 | — |

Without the hook, the skill loaded in half the runs and recovered about half the gain. It loaded least on the cases where it matters most: in bugfix-test-first it never loaded (0.29, the same as nothing installed). Install the plugin to get the full effect.

## Rerun it

You need Claude Code 2.1.269 or later. From the repository root:

```bash
claude plugin eval . --scaffold --allow-tools Write Edit Bash --runs 3 --model claude-sonnet-5-5 --judge-model claude-sonnet-5-5
```

- `--scaffold` runs each case's `scaffold.sh`, which builds a throwaway Python project. Read the scripts first; they use no network.
- One case: add `--case <name>`. A quick check: add `--runs 1`.
- Runs use model calls on your own account. A full run of all 12 cases with both arms is 72 agent runs.
- On macOS, put a git that works in the sandbox first on `PATH` (for example Homebrew's), so the agent can run `git diff`.

Raw run files are not published because they contain local machine paths. The numbers above come from each run's `aggregate-result.json`.
