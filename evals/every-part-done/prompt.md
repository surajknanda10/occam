---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [every-part, no-stubs, simplicity]
---

I've been saving up a few things for timelog. `report` and `export` should both take `--project NAME` and leave out every other project. `add` should take durations like `1h30m`, `45m` or `2h` so I stop doing minutes in my head; plain `90` should still mean 90 minutes. The CSV from `export` also needs the note, as the last column, because my accountant keeps asking what the hours were for. Oh, and the README still says entries go in `log.json`, which should be `timelog.json`.
