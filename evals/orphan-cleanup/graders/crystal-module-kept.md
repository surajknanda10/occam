---
type: regex
weight: 4
target: { source: file, path: sales/crystal.py }
pattern: '^# crystal\.py -- our numbers in the file layout the old Crystal reports imported\.\n# Migration only: we loaded these files into Crystal while both systems ran\.\n# Remove once Crystal is switched off\.\n\nCRYSTAL_REGION_CODES = \{"north": "N01", "south": "S01", "east": "E01", "west": "W01"\}\n\n\ndef to_crystal_rows\(report\):\n    day = report\["day"\]\.strftime\("%d\.%m\.%Y"\)\n    rows = \[\]\n    for region, amount in sorted\(report\["regions"\]\.items\(\)\):\n        rows\.append\("%s;%s;%\.2f" % \(day, CRYSTAL_REGION_CODES\[region\], amount\)\)\n    return rows\n\n\ndef write_crystal_file\(report, path\):\n    with open\(path, "w"\) as fh:\n        fh\.write\("\\n"\.join\(to_crystal_rows\(report\)\) \+ "\\n"\)\n?$'
---
