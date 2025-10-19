# TODO

## Open Tasks

### High Priority

- [ ] Add support for file descriptor numbers in redirections (e.g., `2>&1`, `3<file`)
- [ ] Implement proper error handling and error messages with line/column information
- [ ] Add support for heredocs content parsing (currently parsed but content not extracted)

### Medium Priority

- [ ] Add support for compound commands (`if`, `while`, `for`, `case`, `{...}`, `(...)`)
- [ ] Add support for function definitions
- [ ] Implement reserved word detection (keywords like `if`, `then`, `else`, etc.)
- [ ] Add support for arithmetic expansion `$((...))`
- [ ] Handle parameter expansion modifiers (`${var:-default}`, `${var#pattern}`, etc.)

### Low Priority

- [ ] Add comprehensive POSIX compliance test suite
- [ ] Performance optimization for large command files
- [ ] Add benchmarks comparing to other shell parsers
- [ ] Improve documentation with more examples
- [ ] Add API documentation (YARD)

## Testing & Quality

- [ ] Add fuzzing tests for parser robustness
- [ ] Test against real-world shell scripts
- [ ] Add edge case tests for complex quoting scenarios
- [ ] Test Unicode handling in identifiers and strings
- [ ] Add continuous integration (GitHub Actions)

## Proposals (Not Yet Decided)

### Recursive Command Substitution Parsing

**Status:** Under consideration
**Complexity:** Medium

Currently, command substitutions like `$(date)` extract the command text as a string. We could recursively parse this into a full AST node.

**Pros:**
- Full structural representation
- Enable deep syntax highlighting
- Support complex nested analysis

**Cons:**
- Increased complexity
- May not be needed for most use cases (execution and syntax highlighting work fine with string)
- Context-dependent parsing (different rules inside `$()` vs backticks)

**Decision needed:** Is the added complexity worth it for the use cases?

### Pattern Matching and Glob Expansion

**Status:** Under consideration
**Complexity:** High

Add AST nodes for glob patterns (`*`, `?`, `[...]`) and pattern matching constructs.

**Pros:**
- Enable static analysis of file operations
- Better syntax highlighting for patterns
- Could validate patterns before execution

**Cons:**
- Large scope (patterns in case, parameter expansion, etc.)
- Context-dependent (when is `*` a glob vs literal?)
- May belong in a separate globbing library

**Decision needed:** Should this be in the parser or a separate concern?

### Semantic Analysis Layer

**Status:** Proposed
**Complexity:** High

Add optional semantic analysis on top of the AST:
- Variable scope tracking
- Command availability checking
- Type inference for variables
- Dead code detection

**Pros:**
- Enable linting and static analysis
- Better IDE support
- Catch errors before execution

**Cons:**
- Requires environment context (available commands, etc.)
- Shell semantics are complex and context-dependent
- Significant scope creep from "parser" to "analyzer"

**Decision needed:** Should this be part of the gem or a separate project?

### Alternative Output Formats

**Status:** Proposed
**Complexity:** Low

Add serialization to JSON, YAML, or other formats for interoperability.

**Pros:**
- Easy integration with non-Ruby tools
- Standard interchange format
- Enable visualization tools

**Cons:**
- Struct-based AST already serializes easily
- Added maintenance burden
- JSON loses Ruby-specific benefits

**Decision needed:** Is there demand for this?

### Performance Mode

**Status:** Proposed
**Complexity:** Medium

Add a "fast mode" that skips position tracking and detailed metadata for pure execution use cases.

**Pros:**
- Faster parsing for execution-only scenarios
- Reduced memory usage
- Could enable streaming parsing

**Cons:**
- Two code paths to maintain
- Premature optimization (is current speed insufficient?)
- Adds API complexity

**Decision needed:** Benchmark first to see if optimization is needed.

### Support for Non-POSIX Extensions

**Status:** Proposed
**Complexity:** Variable

Add support for bash/zsh/fish-specific syntax:
- Arrays (`arr=(1 2 3)`)
- Process substitution (`<(cmd)`)
- Extended globs (`!(pattern)`)
- Associative arrays

**Pros:**
- Broader applicability
- Parse real-world scripts more accurately

**Cons:**
- Each shell has different extensions
- Diverges from POSIX focus
- Complexity multiplies quickly

**Decision needed:** Stay POSIX-only or add extension support? If extensions, which shells?

---

## How to Contribute

1. **For open tasks:** Pick one, open an issue to discuss approach, then submit a PR
2. **For proposals:** Open an issue to discuss the proposal before implementing
3. **For new ideas:** Add to proposals section via PR or issue discussion

## Decision Making

Proposals move to "Open Tasks" when:
- Clear consensus on approach
- Benefits outweigh costs
- Maintainer approval
- Implementation plan exists
