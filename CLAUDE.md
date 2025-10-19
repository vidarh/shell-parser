# Claude Code Development Guide

This document provides context and guidance for Claude Code when working on the shell-parser project.

## Project Overview

**shell-parser** is a compact Ruby gem that parses POSIX Shell Command Language syntax into a structured AST. The parser is designed for two primary use cases:

1. **Syntax highlighting** - Precise position tracking and structural representation
2. **Shell execution** - Easy-to-traverse AST for implementing a shell

## Architecture

### Core Components

**Lexer** (`ShellParser::Lexer`)
- Scans input character-by-character
- Produces tokens with position information
- Handles quoting, escaping, and special characters
- Located in `lib/shell_parser.rb` (lines ~71-378)

**Parser** (`ShellParser::Parser`)
- Recursive descent parser
- Consumes tokens to build AST
- Handles operator precedence
- Located in `lib/shell_parser.rb` (lines ~381-513)

**AST Nodes** (Struct-based)
- `Literal` - Plain text with quote_style metadata
- `Variable` - Variable expansions with name and braced flag
- `CommandSub` - Command substitutions with command text
- `Word` - Sequence of parts
- `Command` - Words and redirections
- `Pipeline` - Commands connected by `|`
- `List` - Commands connected by `&&`, `||`, `;`, `&`
- `Redirect` - I/O redirections

### Design Principles

1. **Simplicity** - Clean, understandable code without excessive abstraction
2. **Compactness** - Core parser is ~520 lines
3. **Structured representation** - Not just tokens, but meaningful AST
4. **Quote-aware** - Track quoting context as metadata, not nested structures
5. **Position tracking** - Every node knows its source position

### Key Design Decisions

**Quote style as metadata:** Initially, double-quoted strings had a nested `DoubleQuoted` wrapper node containing parts. This was refactored to track `quote_style` (:none, :single, :double) as metadata on each part. This creates a flatter, simpler structure.

**Parts, not strings:** Words are composed of `Literal`, `Variable`, and `CommandSub` parts rather than being treated as opaque strings. This enables both precise syntax highlighting and easy execution through expansion.

**Command substitution as strings:** Currently, `$(date)` extracts "date" as a string rather than recursively parsing it into an AST. This is intentional for simplicity, though recursive parsing is listed as a proposal in TODO.md.

## Working with the Code

### Running Tests

```bash
rake test                    # Run full test suite
ruby -Ilib:test test/test_lexer.rb   # Run lexer tests only
ruby -Ilib:test test/test_parser.rb  # Run parser tests only
```

### Running Examples

```bash
ruby examples/test.rb              # Basic test examples
ruby examples/demo_simplified.rb   # Structured AST demo
```

### Adding New Features

1. **Check TODO.md** - See if feature is listed and any design notes
2. **Add tests first** - Write tests in `test/` before implementing
3. **Update CHANGELOG.md** - Document changes
4. **Run full test suite** - Ensure no regressions

### Code Style

- Use `frozen_string_literal: true`
- 2-space indentation
- Descriptive variable names
- Comments for non-obvious logic
- Keep methods focused and small

## Common Tasks

### Adding a new operator

1. Add to `Lexer::OPERATORS` hash
2. Add token type handling in `Parser`
3. Add tests in `test/test_lexer.rb` and `test/test_parser.rb`

### Adding a new AST node type

1. Define Struct in module at top of `lib/shell_parser.rb`
2. Add lexer support if needed
3. Add parser support to construct the node
4. Add tests
5. Update README.md AST documentation

### Fixing a parsing bug

1. Add a failing test that demonstrates the bug
2. Fix the lexer or parser
3. Ensure test passes
4. Add additional edge case tests

## Context Management for Claude

This project is designed to be **context-efficient** for AI pair programming:

1. **Compact codebase** - Main file is ~520 lines, can fit in one context window
2. **Clear structure** - Lexer, Parser, and AST nodes are clearly separated
3. **Comprehensive tests** - Tests document expected behavior
4. **TODO.md** - Centralizes open tasks and proposals
5. **Isolated agents** - `.claude/` directory contains specialized agents that run in separate contexts

### Available Agents & Commands

The `.claude/` directory contains both **isolated agents** (run in separate contexts) and **simple commands** (run in main context).

**Agent Commands** (Isolated Context - Don't consume main conversation tokens):
- `/todo-review` - Review and update TODO.md based on current project state
- `/test-coverage` - Analyze test coverage and suggest missing tests
- `/impl-plan` - Create detailed implementation plan for a feature
- `/proposal-eval` - Evaluate a proposal from TODO.md with pros/cons analysis

**Simple Commands** (Main Context - Lightweight):
- `/todo-pick` - Interactive task selection from TODO.md

See `.claude/README.md` for complete documentation on how agents work and when to use each command.

**Key benefit:** Agent commands do heavy file reading and analysis in isolated contexts, keeping your main conversation focused and efficient.

## Debugging Tips

### Lexer issues

Print tokens to see what the lexer produces:
```ruby
lexer = ShellParser::Lexer.new("your command here")
tokens = lexer.tokenize
p tokens
```

### Parser issues

Print AST to see structure:
```ruby
ast = ShellParser.parse("your command here")
p ast
```

### Position tracking issues

Check token positions:
```ruby
tokens.each { |t| puts "#{t.type} at #{t.pos}, len #{t.len}" }
```

## Performance Considerations

The parser is not currently optimized for performance. It prioritizes:
1. Code clarity
2. Correctness
3. Small code size

Performance optimization is listed in TODO.md but should only be pursued if benchmarks show it's needed.

## POSIX Compliance

The parser is based on the [POSIX Shell Command Language specification](https://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html).

**Currently supported:**
- Simple commands
- Pipelines
- Command lists (&&, ||, ;, &)
- Redirections (<, >, >>, etc.)
- Quoting (single, double, backslash)
- Variable expansion ($VAR, ${VAR})
- Command substitution ($(cmd), `cmd`)

**Not yet supported** (see TODO.md):
- Compound commands (if, while, for, case, etc.)
- Function definitions
- Arithmetic expansion
- Parameter expansion modifiers
- Here-document content parsing

## Questions & Decisions

When working on this project, if you encounter ambiguity:

1. **Check TODO.md** - See if there's a proposal discussing it
2. **Check POSIX spec** - Refer to the official specification
3. **Add a proposal** - If uncertain, add to TODO.md proposals section
4. **Ask maintainer** - Open an issue for discussion

## Git Workflow

Standard workflow for changes:

```bash
# Make changes
git add .
git commit -m "Brief description

Detailed explanation if needed"

# For features
git commit -m "Add support for X

This implements X by doing Y.
Closes #123"
```

Follow conventional commit format when possible.

## Release Process

(To be determined - this is v0.1.0, release process not yet established)

## Resources

- [POSIX Shell Spec](https://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html)
- [README.md](README.md) - User-facing documentation
- [TODO.md](TODO.md) - Open tasks and proposals
- [CHANGELOG.md](CHANGELOG.md) - Version history
