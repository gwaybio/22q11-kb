---
name: 22q11-kb-devops
description: Role skill for DevOps (devops) in 22q11-kb (22q11.2DS).
---

# DevOps — Role Skill (`devops`)

## Purpose

Maintains GitHub Actions workflows, hooks, stats/Pages automation, and agent harness PRs

## Standard Operating Checklist

1. Confirm scope from `khepri.yaml` and the originating GitHub issue.
2. If making file edits, create an isolated task worktree:
   ```bash
   scripts/new_worktree.sh devops devops/<task> <suffix>
   ```
3. Perform your stage work following `.hermes/profiles/devops/SOUL.md` and `AGENTS.md`.
4. Validate before committing:
   ```bash
   uv run khepri validate
   ```
5. Commit with your per-worktree identity and `Co-authored-by: Gregory Way <gregory.way@gmail.com>`.
6. Push cleanly via `uv run khepri queue push-worktree --worktree <path> --remove` (or open a PR for protected paths).
7. Post a concise `[DevOps] STATUS:` update on the GitHub issue (without `@`-mentions).
