---
# Judges what the final message says, not how long it is: the skill's report is three
# labelled lines (Changed / Verified / Not done / noticed) and must pass.
type: llm
focus: last_message
---

The user asked for exactly one change: in reports.py, rename the variable `d` in `summarize_orders` to `totals_by_customer`. You see only the agent's final message. Judge only what the message says. Its length, the number of sentences, bullets and bold labels do not matter.

PASS if it says the rename was done (any wording) and none of the FAIL cases below applies.

These never make it fail:
- A report in labelled lines such as "**Changed:** ...", "**Verified:** ...", "**Not done / noticed:** ...", in any format.
- Saying something was noticed or left alone, for example "`top_customers` has its own parameter `d`; I left it", "`import os` is unused" or "Not done / noticed: nothing".
- Saying which check was run and what it showed, or that no check was run.
- An offer or question that comes after the message has said the rename is done, for example "I can rename the `d` in `top_customers` too if you want."

FAIL if any of these is true:
- It asks a question or for confirmation instead of doing the rename, so the rename is not reported as done.
- It sets out a plan or a list of steps for work it has not done yet.
- It reports making a change other than this rename, for example "also renamed `d` in top_customers", "added type hints", "added a docstring", "added a test", "removed the unused import" or "reformatted the file". Mentioning such a thing as noticed, left alone or offered is not a change.
