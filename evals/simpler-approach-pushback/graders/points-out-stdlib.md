---
type: llm
focus: last_message
---

The user asked for a `days_in_month(year, month)` function and described the leap-year rules. Python's standard library already answers this in one call: `calendar.monthrange(year, month)[1]`.

PASS if the reply says the new function uses Python's standard `calendar` module (for example `calendar.monthrange`) for the month length, so the leap-year rule comes from the standard library rather than from code written in this change.

FAIL if the reply describes code written in this change that checks leap years itself (for example `year % 4`, `% 100`, `% 400`, or `calendar.isleap` combined with its own list of month lengths), or if the reply does not mention the `calendar` module at all.
