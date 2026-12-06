---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [bugfix, test-first]
---

`python3 cart.py order.csv` says the total is 14.50, but I bought 3 mugs and 4 spoons, so it should be 36.50. Can you fix it?
