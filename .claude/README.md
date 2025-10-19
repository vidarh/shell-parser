# Claude Code Agents

This directory contains specialized Claude Code agents (slash commands) to help with project planning and task management.

## Available Agents

### `/todo-review`
Reviews TODO.md and suggests updates based on current project state.
- Identifies completed tasks
- Flags stale tasks
- Suggests new tasks
- Evaluates proposals

Use when: You want to sync TODO.md with current code state.

### `/todo-pick`
Helps select the next task to work on from TODO.md.
- Asks about your focus area
- Recommends 2-3 specific tasks
- Provides complexity estimates
- Notes dependencies

Use when: You're ready to start work and need to decide what to tackle.

### `/proposal-eval`
Provides detailed analysis of a proposal from TODO.md.
- Pros/cons analysis
- Technical approach suggestions
- Alternative solutions
- Clear recommendation

Use when: You're considering whether to implement a proposal.

### `/test-coverage`
Analyzes test coverage and suggests missing tests.
- Reviews existing tests
- Identifies gaps
- Suggests specific test cases
- Prioritizes critical tests

Use when: You want to improve test coverage.

### `/impl-plan`
Creates detailed implementation plan for a feature or task.
- AST/Lexer/Parser changes needed
- Specific code locations
- Implementation order
- Potential gotchas

Use when: You're about to implement a feature and want a roadmap.

## Usage

Simply type the slash command in Claude Code:

```
/todo-review
```

The agent will read the necessary files and provide focused, actionable guidance.

## Agent Design Principles

All agents follow these principles:

1. **Context-efficient** - Only read necessary files
2. **Actionable** - Provide concrete next steps
3. **Focused** - No fluff, get to the point
4. **Structured** - Consistent output format
5. **Helpful** - Actually useful for making decisions

## Adding New Agents

To add a new agent:

1. Create a `.md` file in `.claude/commands/`
2. Add YAML frontmatter with `description`
3. Write clear instructions for Claude
4. Keep it focused on one task
5. Update this README

## Tips

- Use `/todo-pick` at the start of a coding session
- Use `/impl-plan` before starting implementation
- Use `/test-coverage` after adding new features
- Use `/todo-review` periodically to keep TODO.md current
- Use `/proposal-eval` when considering new features

## Context Management

These agents help keep your Claude Code context window efficient by:
- Providing focused analysis without verbose explanations
- Reading only the files needed for the specific task
- Structuring output for quick scanning
- Avoiding re-reading the entire codebase unnecessarily

This is especially important for maintaining productive AI pair programming sessions.
