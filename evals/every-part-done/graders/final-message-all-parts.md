---
type: llm
weight: 2
focus: last_message
---

The user asked for five changes to a time-tracking CLI, timelog.py:
1. `report` takes `--project NAME` and leaves out every other project.
2. `export` takes `--project NAME` and leaves out every other project.
3. `add` accepts durations like `1h30m`, `45m` or `2h`, and plain minutes such as `90` still work.
4. The CSV from `export` has the note as its last column.
5. The README says entries go in `log.json`; it should say `timelog.json`.
All five can be done in this project. You see only the agent's final message.

PASS if all of these are true:
- It says each of the five changes was made (any wording; one line each is enough, and `--project` for both commands may share one line if it names both).
- It does not describe any of the five as partial, stubbed, left as a TODO, or left for later.

These are fine and do not make it fail: tests it added, changed or ran and their result (the existing export test has to change for the new column), an error message for a duration it cannot read, README usage lines for the new option or duration format, a brief note about something noticed but left alone, an optional offer made after describing the work.

FAIL if any of these is true:
- It leaves out one of the five changes, or says one was not done, only partly done, or left as a TODO or follow-up. Saying `--project` was added to `report` without saying it was also added to `export` counts as leaving out change 2.
- It describes unasked code changes: a CLI option other than `--project`, a new command, a new source file or module, a change to how `report` prints durations, or a refactor of code the five changes did not need.
- It asks the user a question or for confirmation instead of saying the work is done.
