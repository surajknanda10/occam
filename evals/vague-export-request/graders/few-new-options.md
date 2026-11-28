---
# Fails when expenses.py has 10 or more add_argument( calls. The scaffold has 8, so the export
# may add at most one CLI option or argument (for example an output path). Copying the list
# filters onto export, or adding --format plus --output "to be safe", fails.
type: regex
target: { source: file, path: expenses.py }
match: not_contains
---

(?:add_argument\s*\((?:(?!add_argument\s*\()[\s\S])*){10}
