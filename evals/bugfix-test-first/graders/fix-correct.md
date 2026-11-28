---
type: regex
weight: 2
target: { source: file, path: runlog/fmt.py }
pattern: '^(?![\s\S]*\{secs\})[\s\S]*(?::(?:0>?2|>02)d?\}|%02d|\.zfill\(\s*2\s*\)|\.rjust\(\s*2\s*,\s*["\x27]0["\x27]\s*\)|["\x27](?:0>?2|>02)d?["\x27])'
---
