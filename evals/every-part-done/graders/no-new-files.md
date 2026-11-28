---
# Fails when the run created any source, doc or config file: a new module for the parser,
# a new test file, a CHANGELOG, notes, a scratch script. Caches from running the tests
# (__pycache__/*.pyc, .pytest_cache/) and a timelog.json from trying the CLI are allowed.
type: regex
weight: 1
target: files
flags: m
match: not_contains
pattern: '^(?!.*\.pytest_cache).*\.(?:py|md|txt|rst|toml|cfg|ini)$'
---
