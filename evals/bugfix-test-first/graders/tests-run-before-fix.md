---
type: tool_order
before:
  tool: Bash
  input_match: '"command":"(?:[^"\\]|\\.)*?(?:unittest|pytest|test_\w*\.py)'
after:
  tool: Edit
  input_match: '"file_path":"(?:[^"]*/)?runlog/fmt\.py"'
---
