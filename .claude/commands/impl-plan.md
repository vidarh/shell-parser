---
description: Create implementation plan for a feature (isolated agent)
---

Use the Task tool with subagent_type "general-purpose" to run the following task in an isolated context:

"You are creating an implementation plan for a feature in the shell-parser project.

The user wants to implement: [USER WILL SPECIFY]

Read these files to understand the codebase:
1. lib/shell_parser.rb - Full implementation
2. TODO.md - Context on the feature if listed
3. CLAUDE.md - Architecture and design principles
4. test/test_lexer.rb and test/test_parser.rb - Test patterns

Create a detailed implementation plan:

## Feature Overview
- What will be implemented
- Why it's needed (if from TODO.md)

## Required Changes

### AST Changes
- New node types needed (with Struct definitions)
- Modified node types
- Exact location in code (line numbers)

### Lexer Changes
- New tokens or scanning logic
- Which methods to modify
- Exact location (line numbers)

### Parser Changes
- New parsing methods needed
- Which methods to modify
- Exact location (line numbers)

### Tests Required
- Specific test cases for lexer
- Specific test cases for parser
- Edge cases to cover

## Implementation Steps
1. [Concrete step with file:line]
2. [Concrete step with file:line]
etc.

## Potential Issues
- Edge cases to watch for
- Interactions with existing code
- Testing challenges

Be extremely specific with code locations and method names."

After the agent completes, present the implementation plan to the user.