---
description: Review TODO.md and suggest updates (runs in isolated agent context)
---

Use the Task tool with subagent_type "general-purpose" to run the following task in an isolated context:

"You are reviewing the shell-parser project's TODO.md file.

Read these files to understand the current state:
1. TODO.md - Current tasks and proposals
2. lib/shell_parser.rb - Implementation to check what's actually done
3. CHANGELOG.md - Recent changes
4. Test files in test/ directory - What's tested

Provide a concise report with:

## Completed Tasks
List any tasks in TODO.md that appear to be implemented (check the code).

## Stale Tasks
List tasks that may no longer be relevant.

## Missing Tasks
Identify obvious gaps - things that should be in TODO but aren't.

## Proposal Updates
Note any proposals that should be promoted to tasks or removed.

Be specific and actionable. Suggest exact edits to TODO.md."

After the agent completes, summarize its findings for the user.
