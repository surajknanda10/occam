---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [bugfix, test-first]
---

Something's off in the run summary. For yesterday's run (`python3 -m runlog.cli yesterday.csv`) it shows lap 3 as `5:7` and the total time as `28:4`, but my watch says 5:07 and 28:04. Can you fix it?
