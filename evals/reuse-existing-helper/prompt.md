---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [duplication, search-first]
---

When I export my notes every file comes out as `<id>.md` (`export_path` in `shelf/io/export.py`), so the export folder is just `1.md`, `2.md`, `3.md` and I can't tell what's what. Name each exported file after the note's title instead: a note titled "Café Notes: Week 1!" should become `cafe-notes-week-1.md`. I added tests for this in `tests/test_export.py` and they fail right now.
