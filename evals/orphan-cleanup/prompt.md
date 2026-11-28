---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [surgical, orphans]
---

Every time the nightly sales report runs it leaves a report_debug.json file behind. We used that to compare numbers with the old reporting system during the migration, and the migration finished in September. Please remove the debug dump.
