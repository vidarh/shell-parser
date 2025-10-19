---
description: Analyze test coverage and suggest missing tests (isolated agent)
---

Use the Task tool with subagent_type "general-purpose" to run the following task in an isolated context:

"You are analyzing test coverage for the shell-parser project.

Read these files:
1. lib/shell_parser.rb - Full implementation
2. test/test_lexer.rb - Lexer tests
3. test/test_parser.rb - Parser tests

Provide a focused analysis:

## Coverage Summary
- What % of features are tested (rough estimate)
- Key gaps in coverage

## Critical Missing Tests
List 3-5 specific test cases that would most improve coverage:

1. **[Feature/scenario]** - Why critical, what it would test
2. **[Feature/scenario]** - Why critical, what it would test
etc.

## Suggested Test Code
For the top 2 missing tests, provide actual minitest code that could be added.

Be specific and actionable."

After the agent completes, summarize its findings for the user.