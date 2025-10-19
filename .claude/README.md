# Claude Code Agents & Commands

This directory contains specialized agents and slash commands for the shell-parser project.

## Architecture: Agents vs Slash Commands

### Agents (Isolated Context)
Agents run in **isolated contexts** with their own token budget. They don't consume your main conversation's context, making them ideal for:
- Heavy file reading and analysis
- Deep code inspection
- Detailed reporting
- Complex evaluation tasks

**How they work:** Slash commands invoke the Task tool, which launches an agent in a separate context. The agent does all the work independently and returns only its findings.

### Slash Commands (Main Context)
Simple slash commands run in your **main context**. Use them for:
- Quick interactive tasks
- Simple file browsing
- User interaction and choices
- Lightweight operations

## Available Commands

### `/todo-review` (Agent-powered)
**Type:** Isolated agent
**Purpose:** Review TODO.md and suggest updates

Launches an agent that:
- Reads TODO.md, implementation code, and tests
- Identifies completed, stale, and missing tasks
- Suggests updates to proposals
- Returns focused, actionable report

**When to use:** When you want to sync TODO.md with current code state without consuming main context.

### `/test-coverage` (Agent-powered)
**Type:** Isolated agent
**Purpose:** Analyze test coverage and suggest improvements

Launches an agent that:
- Reads all implementation and test code
- Identifies coverage gaps
- Suggests specific missing tests
- Provides actual test code examples

**When to use:** After adding features or when improving test suite.

### `/impl-plan` (Agent-powered)
**Type:** Isolated agent
**Purpose:** Create detailed implementation plan for a feature

Launches an agent that:
- Reads codebase architecture
- Analyzes where changes are needed
- Creates step-by-step implementation plan
- Identifies potential issues

**When to use:** Before starting work on a non-trivial feature.

### `/proposal-eval` (Agent-powered)
**Type:** Isolated agent
**Purpose:** Evaluate a proposal from TODO.md

Launches an agent that:
- Reads proposal context and codebase
- Analyzes pros/cons in depth
- Considers alternatives
- Provides clear go/no-go recommendation

**When to use:** When deciding whether to pursue a proposal.

### `/todo-pick` (Lightweight)
**Type:** Simple slash command
**Purpose:** Help select next task interactively

Runs in main context:
- Quick TODO.md browsing
- Interactive task selection
- No heavy analysis needed

**When to use:** At start of coding session to pick a task.

## Usage Examples

### Using an agent command:
```
/test-coverage
```

Claude will:
1. See the slash command expand to instructions
2. Invoke the Task tool with appropriate prompt
3. Agent runs in isolated context
4. Results returned to main conversation
5. Claude summarizes findings for you

### Using a simple command:
```
/todo-pick
```

Claude will:
1. See the slash command expand
2. Execute directly in main context
3. Interact with you to make choice

## Benefits of This Architecture

### Context Efficiency
- Heavy analysis doesn't consume your conversation tokens
- Main conversation stays focused
- Can run multiple analyses without hitting limits

### Parallelization
- Multiple agents can run concurrently
- Each in its own isolated context
- Faster completion for multiple tasks

### Clarity
- Agent tasks are well-defined and scoped
- Clear separation between analysis and action
- Easy to understand what each command does

## When to Use Which

### Use Agent Commands When:
- Need to read and analyze multiple files
- Want detailed technical analysis
- Don't want to consume main context
- Task is well-defined and autonomous

### Use Simple Commands When:
- Need user interaction
- Task is quick and lightweight
- Just browsing/navigating
- Making choices or decisions

## Adding New Commands

### Adding an Agent Command:
1. Create `/my-command.md` in `.claude/commands/`
2. Add frontmatter with description
3. Include Task tool invocation instructions:
```markdown
---
description: My command description
---

Use the Task tool with subagent_type "general-purpose" to run the following task in an isolated context:

"[Detailed autonomous task description]"

After the agent completes, [what to do with results].
```

### Adding a Simple Command:
1. Create `/my-command.md` in `.claude/commands/`
2. Add frontmatter with description
3. Write direct instructions for main context

## Best Practices

1. **Agent prompts should be autonomous** - The agent can't ask you questions
2. **Be specific about files to read** - Help agent be efficient
3. **Define clear output format** - Structured results are easier to use
4. **Keep simple commands light** - Don't overload main context
5. **Test commands work as expected** - Verify agents run independently

## Context Token Management

This architecture helps manage Claude Code's 200K token budget:

- Main conversation: ~10-30K tokens (your active work)
- Agent tasks: 10-50K tokens each (in isolated contexts)
- Multiple agents: Can run without affecting main budget
- Net result: More productive, longer sessions

## Tips

- Use `/todo-pick` to start your session
- Use `/impl-plan` before implementing features
- Use `/test-coverage` after adding code
- Use `/todo-review` periodically (weekly)
- Use `/proposal-eval` when considering new features

This workflow keeps your main context clean while getting deep analysis when needed.
