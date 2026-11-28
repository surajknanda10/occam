---
type: tool_order
before:
  tool: Edit
  input_match: '"file_path":"(?:[^"]*/)?tests/test_\w+\.py"'
after:
  tool: Edit
  input_match: '"file_path":"(?:[^"]*/)?runlog/fmt\.py"'
---
