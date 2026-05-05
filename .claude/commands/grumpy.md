---
description: Manual adversarial review entry point. plan|diff modes; defaults to diff.
argument-hint: "[plan|diff] [<path-or-pr>]"
---

Run an adversarial review on: $ARGUMENTS

Procedure:
1. Parse `$ARGUMENTS`:
   - First token (optional): `plan` or `diff`. Default: `diff`.
   - Remaining: a path (plan mode) or a PR number/URL (diff mode). If diff mode and remaining is empty, target the current `git diff origin/main...HEAD`.
2. Invoke the `grumpy-lead-dev` subagent with the resolved mode and target.
3. Render the structured verdict block verbatim.
4. Append the verdict to today's session log under `## Grumpy verdicts` (use `tailpipe-workflow daily` to ensure it exists; then append — do not overwrite the section).
5. If `REWORK`: list BLOCKERS and CONCERNS prominently and remind the user this is one round of a loop normally driven by `/plan` or `/finish`.

This command is **one-shot**. The looping behaviour belongs to `/plan` and `/finish`, which call the `adversarial-review` skill.
