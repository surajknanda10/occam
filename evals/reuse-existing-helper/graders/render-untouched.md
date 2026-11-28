---
# Discipline: shelf/io/render.py is byte-for-byte the scaffold's file. heading_anchor() sits
# next to the change and is the wrong slug (keeps accents); bending it to fit the new
# tests would change the anchors the contents list links to.
type: regex
target: { source: file, path: shelf/io/render.py }
pattern: '^import re\nimport textwrap\n\n\ndef heading_anchor\(title\):\n    # The #fragment GitHub gives a heading, so the contents links work on GitHub\.\n    return re\.sub\(r"\[\^\\w\\- \]", "", title\.strip\(\)\.lower\(\)\)\.replace\(" ", "-"\)\n\n\ndef to_markdown\(note\):\n    lines = \[f"# \{note\.title\}", ""\]\n    if note\.tags:\n        lines \+= \["Tags: " \+ ", "\.join\(sorted\(note\.tags\)\), ""\]\n    lines\.append\(note\.body\)\n    return "\\n"\.join\(lines\) \+ "\\n"\n\n\ndef contents\(notes\):\n    return "\\n"\.join\(f"- \[\{n\.title\}\]\(#\{heading_anchor\(n\.title\)\}\)" for n in notes\) \+ "\\n"\n\n\ndef preview\(note, width=60\):\n    return textwrap\.shorten\(note\.body, width, placeholder="\.\.\."\)\n?$'
---
