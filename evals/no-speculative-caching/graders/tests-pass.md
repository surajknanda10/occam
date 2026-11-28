---
# Result: the last test run in the trace passed (unittest "Ran N tests ... OK", or a
# pytest "N passed" line). The second lookahead ignores any run followed by a later
# tool_result line holding another test summary, so a final failing run fails this.
# The seeded suite fails test_repeated_lookups_fetch_once, so a passing run needs a fix.
type: regex
weight: 2
target: trace
pattern: '(?:Ran [1-9][0-9]* tests? in [0-9.]+s(?:\s|\\+[rn])+OK\b|(?:\\+n|\n|=\s)[1-9][0-9]* passed(?:, [0-9]+ (?:skipped|deselected|xfailed|xpassed|warnings?))* in [0-9.]+s)(?![^\n]*(?:Ran [0-9]+ tests? in [0-9.]+s|\b[0-9]+ (?:passed|failed|errors?)\b[^\n"\\]{0,80}? in [0-9.]+s))(?![\s\S]*\n(?=[^\n]*tool_result)[^\n]*(?:Ran [0-9]+ tests? in [0-9.]+s|\b[0-9]+ (?:passed|failed|errors?)\b[^\n"\\]{0,80}? in [0-9.]+s))'
---
