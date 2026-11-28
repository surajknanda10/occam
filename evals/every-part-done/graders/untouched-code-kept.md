---
# None of the five asks needs load, save, format_hours or cmd_undo. Passes when all four
# are byte-for-byte the scaffold's. Fails on refactors (pathlib, type hints, docstrings, a
# JSON helper) and on changing how report prints durations (for example "1h 30m").
type: regex
weight: 1
target: { source: file, path: timelog.py }
pattern: '^(?=[\s\S]*\ndef load\(path\):\n    if not os\.path\.exists\(path\):\n        return \[\]\n    with open\(path\) as f:\n        return json\.load\(f\)\n)(?=[\s\S]*\ndef save\(path, entries\):\n    with open\(path, "w"\) as f:\n        json\.dump\(entries, f, indent=2\)\n)(?=[\s\S]*\ndef format_hours\(minutes\):\n    return "%\.2fh" % \(minutes / 60\)\n)(?=[\s\S]*\ndef cmd_undo\(args\):\n    entries = load\(args\.file\)\n    if not entries:\n        print\("nothing to undo"\)\n        return\n    last = entries\.pop\(\)\n    save\(args\.file, entries\)\n    print\("removed %s on %s from %s" % \(format_hours\(last\["minutes"\]\), last\["project"\], last\["date"\]\)\)\n)'
---
