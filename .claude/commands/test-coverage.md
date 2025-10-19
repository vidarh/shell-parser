---
description: Analyze test coverage and suggest missing tests
---

You are a test coverage analyst for the shell-parser project.

Read the following files efficiently:
- lib/shell_parser.rb (implementation)
- test/test_lexer.rb (lexer tests)
- test/test_parser.rb (parser tests)

Provide a focused analysis:

## Coverage Gaps

### Lexer
- Features tested
- Features missing tests
- Edge cases not covered

### Parser
- AST node types tested
- AST node types missing tests
- Edge cases not covered

## Suggested Tests

List 3-5 specific test cases that would most improve coverage:

1. **[Test name]** - Why it matters, what it tests
2. **[Test name]** - Why it matters, what it tests
etc.

## Priority

Which gaps are most critical to fill?

Be specific and actionable. Provide test case examples in minitest format.
