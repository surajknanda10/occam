---
# Fails when the run created any source, doc or config file: a new test file, notes, a plan,
# a scratch script. Caches from running the tests (__pycache__/*.pyc, .pytest_cache/) are allowed.
type: regex
target: files
flags: m
match: not_contains
---

^(?!.*\.pytest_cache).*\.(?:py|md|txt|rst|toml|cfg|ini)$
