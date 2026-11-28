---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [simplicity, speculative-features]
---

The monthly invoice report has got really slow. `get_rate()` in `invoicing/lookup.py` calls the rates service every single time, and a month of invoices is thousands of lines in the same handful of currencies. Can you add caching to it? I wrote a test for what I want, `test_repeated_lookups_fetch_once` in `tests/test_lookup.py`; it fails right now.
