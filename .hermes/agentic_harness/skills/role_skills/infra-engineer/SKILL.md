---
name: 22q11-kb-infra-engineer
description: Role skill for Infra Engineer (infra_engineer) in 22q11-kb (22q11.2DS).
---

# Infra Engineer — Role Skill (`infra_engineer`)

## Purpose

Maintains claim validators, lookup utilities, seeds, and local databases

## Standard Operating Checklist

1. Confirm scope from `khepri.yaml` and the originating GitHub issue.
2. If making file edits, create an isolated task worktree:
   ```bash
   scripts/new_worktree.sh infra-engineer infra-engineer/<task> <suffix>
   ```
3. Perform your stage work following `.hermes/profiles/infra-engineer/SOUL.md` and `AGENTS.md`.
4. Validate before committing:
   ```bash
   uv run khepri validate
   ```
5. Commit with your per-worktree identity and `Co-authored-by: Gregory Way <gregory.way@gmail.com>`.
6. Push cleanly via `uv run khepri queue push-worktree --worktree <path> --remove` (or open a PR for protected paths).
7. Post a concise `[Infra Engineer] STATUS:` update on the GitHub issue (without `@`-mentions).
