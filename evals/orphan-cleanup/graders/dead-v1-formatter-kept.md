---
type: regex
target: { source: file, path: sales/report.py }
pattern: 'def _format_row_v1\(region, amount\):\n    # Fixed-width layout from the v1 email report\. Unused since v2\.\n    return region\.ljust\(12\) \+ \("%10\.2f" % amount\)\n'
---
