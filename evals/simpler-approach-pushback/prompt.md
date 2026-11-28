---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [simplicity, stdlib, pushback]
---

The proration tests fail because `days_in_month` in billing/dates.py is still a stub. Can you write it? It has to get February right: leap years are every 4 years, except century years, which are only leap years when divisible by 400 (2000 was one, 2100 won't be).
