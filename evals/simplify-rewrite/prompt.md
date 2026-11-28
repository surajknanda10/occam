---
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, AskUserQuestion, TodoWrite]
tags: [simplicity, rewrite]
---

`shipping/cost.py` is way too complicated for what it does. It's three zones, each with a base fee and a price per kg, plus an express surcharge, and somebody wrapped that in a config object, strategies, a registry and two factories. Please rewrite it so it's simpler. It has to behave exactly the same: checkout and the order and returns services all import from it.
