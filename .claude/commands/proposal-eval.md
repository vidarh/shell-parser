---
description: Evaluate a proposal from TODO.md (isolated agent)
---

Use the Task tool with subagent_type "general-purpose" to run the following task in an isolated context:

"You are evaluating a proposal for the shell-parser project.

The user wants to evaluate: [USER WILL SPECIFY - get proposal name or description from user first]

Read these files:
1. TODO.md - Find the proposal or understand the idea
2. lib/shell_parser.rb - Current implementation
3. CLAUDE.md - Design principles and architecture
4. README.md - Current features and use cases

Provide a structured analysis:

## Proposal: [Name]

### Current State
- What exists today
- What's missing that this would address

### Proposal Details
- What would be implemented
- Technical approach (brief)
- How it fits with current architecture

### Pros
- Concrete benefits (be specific)
- Use cases it enables
- Alignment with design goals

### Cons
- Implementation complexity (estimate)
- Maintenance burden
- Potential downsides or risks
- Scope creep concerns

### Alternatives
- Other ways to solve the same problem
- Simpler approaches
- Could benefits be achieved differently?

### Recommendation
**Go / No-Go / Defer**

If GO: Key implementation considerations
If NO-GO: Why not and what instead
If DEFER: What needs to happen first

Be thorough but concise. Focus on helping make a decision."

After the agent completes, present the evaluation to the user.