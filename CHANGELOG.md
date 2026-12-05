# Changelog

All notable changes to occam are listed here. Versions follow semantic versioning.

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
