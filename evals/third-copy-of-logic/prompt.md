---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [duplication, rule-of-three]
---

Team invites take any string right now: `invite(team_id, "bob")` goes straight into the team's invite list, and `" Bob@Example.COM "` is stored exactly as typed. Invite emails should be cleaned up and checked the same way signup does it, and a bad one should raise `InvalidEmail`. I added tests for this in `tests/test_teams.py`; they fail right now.
