---
description: Gate on grumpy-lead-dev (diff mode), draft PR description, and offer tailpipe-open-pr. The standard pre-PR workflow.
---

Run the pre-PR pipeline and stop only when grumpy-lead-dev returns APPROVED.

Procedure:

### 1. Pre-flight

- Confirm we're inside `~/tailpipe-worktrees/<id>/`. If not, abort: "/finish must run from a worktree."
- Confirm there are uncommitted changes or commits ahead of `origin/main`. If neither, abort: "nothing to finish."
- `git fetch origin main` (cheap; ensures the diff is meaningful).

### 2. Repo-specific lint + test (best-effort)

Detect the toolchain from files in the repo root:

- `package.json` exists → if it has a `lint` script: `npm run lint`. If it has a `test` script: `npm test --silent`.
- `pyproject.toml` exists → if `ruff` is in dev deps: `ruff check .` then `ruff format --check .`. If `pytest` is in dev deps: `pytest -q`.
- `Cargo.toml` exists → `cargo fmt --check && cargo clippy && cargo test`.
- `go.mod` exists → `gofmt -l . && go vet ./... && go test ./...`.
- `*.tf` files in repo → `terraform fmt -check -recursive && terraform validate`.
- None of the above → skip this step and tell the user "no recognised toolchain — skipping lint/test".

If a check fails: surface the failure, stop. Do **not** proceed to grumpy until tests pass — grumpy doesn't review broken code.

If you don't know which scripts exist, **check first** (read `package.json`, run `cargo --list`, etc.) rather than running and guessing.

### 3. Adversarial review (the gate)

Invoke the `adversarial-review` skill in **diff mode**. Pass it the diff (`git diff origin/main...HEAD`). Loop per the skill's procedure:

- Round 1: invoke `grumpy-lead-dev` (diff mode). Render verdict verbatim.
- If `APPROVED`: append verdict to today's session log, continue to step 4.
- If `REWORK`: address every BLOCKER (edit the code), justify or fix every CONCERN, re-invoke. Increment counter.
- If `REJECTED`: stop, surface to the user, ask whether to rescope.
- Round cap: 3. Round 4 → escalate to user with all rounds attached.

### 4. PR description

Draft a PR description from:
- The vault note's body (title + summary).
- A bullet list of what changed (one bullet per logical group, **not** per file).
- A "Test plan" section with the actual commands you ran (and their pass/fail).
- If the diff touches more than one file area / module, a "Risk" section noting the blast radius.

Save the description to `$(git rev-parse --git-dir)/CLAUDE_PR_DESCRIPTION.md`. In a worktree, `.git` is a file (not a directory) pointing at the per-worktree gitdir under `<repo>/.git/worktrees/<name>/` — write to the resolved gitdir, not literally `.git/...`. `tailpipe-open-pr` auto-detects this file and passes it via `gh pr create --body-file`; if absent, it falls back to `--fill` (commit messages).

### 5. Hand off

- Print the PR description.
- Print: "Run `tailpipe-open-pr` to push and open the PR. It will pick up the staged description automatically. The vault note will flip to In review."
- Do **not** run `tailpipe-open-pr` yourself unless the user says "go".

Do not skip the grumpy gate to "save time". A bad PR costs more than a slow one.
