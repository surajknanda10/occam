# Changelog

All notable changes to occam are listed here. Versions follow semantic versioning.

## [1.1.3] - 2026-12-06

The skill's rules are the same as in 1.1.2.

### Changed

- Plugin icon redrawn: a bold black O cut by a razor line, on an amber disc in a dark rounded tile, with transparent corners.

## [1.1.2] - 2026-12-06

The skill's rules are the same as in 1.1.1.

### Added

- Plugin icon (`logo.png`, set as `icon` in `.claude-plugin/plugin.json`). Only Anthropic's plugin directory reads it; Claude Code ignores it.
- Copilot CLI first look in `docs/EVALS.md`: with the plugin, 2 of 2 runs wrote the test; without it, 0 of 2.
- Haiku check in `docs/EVALS.md`: 119 of 120 runs of `bugfix-no-tests` passed every check on 1.1.1. The other run wrote to a wrong file path and was denied; nothing in the skill names a path, so it is unchanged.

## [1.1.1] - 2026-12-06

### Fixed

- A bug in a project with no tests could be fixed without writing one: Claude Haiku did this in 5 of 5 runs. The skill now says to create a small test file.

### Added

- Eval case `bugfix-no-tests`.

## [1.1.0] - 2026-12-05

### Added

- Codex: `.agents/plugins/marketplace.json`, so `codex plugin add occam@surajknanda` works. Install and startup hook tested with codex-cli 0.137.0 and 0.174.0; first real sessions are in `docs/EVALS.md`. The README says which `AGENTS.md` line to add so Codex writes tests.
- Grok Build app (formerly Cursor): `.cursor-plugin/` manifests and a session-start hook. Not tested yet.
- Copilot CLI: the session-start hook prints the JSON that Copilot reads. Install, skill listing and startup hook tested with Copilot CLI 1.0.121 in offline mode, not a real session.
- `scripts/run_evals.py`, to run the eval cases with agents other than Claude Code. It checks files only and needs Python 3.13 or newer and Node.js.

### Changed

- The session-start message no longer names a tool that only Claude Code has. Claude Code still loaded the skill in 8 of 8 check runs.

## [1.0.1] - 2026-12-05

### Fixed

- A one-line bug fix could be treated as a small task and skip the failing test. The skill now says a bug fix is never a small task, so it follows "reproduce first". Retest results are in `docs/EVALS.md`.

## [1.0.0] - 2026-11-28

First release.

### Added

- `occam` skill (`skills/occam/SKILL.md`): do every part of the request, size the task, think first, reuse before writing, write the minimum, no defensive code for impossible cases, change only what the task needs, reproduce bugs with a test first, pin behaviour before rewrites, prove it, and a fixed report.
- SessionStart hook that tells Claude to load occam at the start of every session.
- Marketplace `surajknanda`, so the repo installs with `/plugin marketplace add surajknanda10/occam` and `/plugin install occam@surajknanda`.
- Release plan (`docs/PLAN.md`).
- Eval suite: twelve cases that check doing every part of a request, asking before building, not over-asking, reusing existing code, not pasting a third copy, surgical bug fixes, cleaning up only your own leftovers, no speculative features, behaviour-preserving rewrites, reproducing a bug with a test before fixing it, no defensive code for impossible cases, and using the standard library instead of hand-built code.
- Eval results on Claude Sonnet 5.5, Haiku 5.5 and Opus 5.5, with every case and how it was checked (`docs/EVALS.md`).
- Plugin manifest.
