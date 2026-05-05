---
name: adversarial-review
description: Governs the iteration loop for the grumpy-lead-dev adversarial review. Use whenever a plan is finalised or a diff is about to become a PR. Loops until APPROVED or escalates after 3 rounds.
---

# Adversarial review loop

The `grumpy-lead-dev` subagent returns a structured verdict. This skill is the loop that turns one verdict into a decision.

## When to run this skill

- **Plan mode** — at the end of `/plan`, before declaring a plan ready. Also automatically at the end of any `planner` agent run.
- **Diff mode** — at the start of `/finish`, before drafting a PR description. Also before any direct call to `tailpipe-open-pr`.

## Procedure

1. **Round 1:** invoke `grumpy-lead-dev` with the target (plan path or diff). Capture the full verdict block.

2. **Parse the verdict.** It will be one of `APPROVED`, `REWORK`, `REJECTED`.

3. **If APPROVED:**
   - Append the verdict to today's session log under `## Grumpy verdicts` (use `tailpipe-workflow daily` to ensure the log exists, then append the block — do not rewrite the section).
   - Continue to the next step in the calling command (PR draft, plan ready, etc.).
   - Done.

4. **If REWORK:**
   - List BLOCKERS to the user (and on diff mode: yourself — fix them).
   - For each BLOCKER, address it: edit the plan file or the code to remove the gap.
   - For each CONCERN, either address it or write a one-line justification under a `## Reviewer responses` section in the plan / a code comment near the relevant line. Justifications must be specific ("not fixing X because the new ADR Y supersedes it"; not "doesn't apply").
   - NITS are optional; do not loop on them.
   - Increment the round counter. Re-invoke `grumpy-lead-dev` against the updated target.

5. **If REJECTED:**
   - Stop the loop.
   - Surface the verdict to the user verbatim, with the RATIONALE.
   - Ask whether to (a) rescope and start over, (b) override and proceed despite REJECTED (the user should explicitly say so; do not assume), or (c) shelve the work.
   - Do not retry without user input.

6. **Round cap = 3.** If the third invocation does not return APPROVED, stop the loop and escalate to the user with all three rounds' verdicts attached. Do not silently keep iterating — three failed rounds means either the planner/coder isn't engaging with the feedback or the work needs human reframing.

## Audit trail

Every verdict (every round) gets appended to `~/obsidian/30-Sessions/<today>.md` under the `## Grumpy verdicts` heading. Format:

```
### <YYYY-MM-DD HH:MM> — <plan|diff> — round <n>

VERDICT: ...
BLOCKERS: ...
CONCERNS: ...
NITS: ...
RATIONALE: ...
```

Use `tailpipe-workflow daily` to ensure the file exists. Then append (do not overwrite the section).

## What this skill does NOT do

- Does not generate the plan or write the code. That's the calling command's job.
- Does not soften or filter the grumpy verdict. Render it verbatim.
- Does not skip iterations because "this is small". Three rounds is the cap, not the floor — the floor is one round.
- Does not invoke claude-mem. Memory is upstream of the plan/diff, not part of the review.
