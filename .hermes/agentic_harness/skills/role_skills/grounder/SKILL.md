---
name: 22q11-kb-grounder
description: Role skill for Grounder (grounder) in 22q11-kb (22q11.2DS).
---

# Grounder — Role Skill (`grounder`)

## Purpose

Grounds extracted entities and triples to canonical ontology CURIEs via RTX-KG2/OLS4/SRI (FETA Stage 2)

## Standard Operating Checklist

1. Confirm scope from `khepri.yaml` and the originating GitHub issue.
2. If making file edits, create an isolated task worktree:
   ```bash
   scripts/new_worktree.sh grounder grounder/<task> <suffix>
   ```
3. Perform your stage work following `.hermes/profiles/grounder/SOUL.md` and `AGENTS.md`.
4. Validate before committing:
   ```bash
   uv run khepri validate
   ```
5. Commit with your per-worktree identity and `Co-authored-by: Gregory Way <gregory.way@gmail.com>`.
6. Push cleanly via `uv run khepri queue push-worktree --worktree <path> --remove` (or open a PR for protected paths).
7. Post a concise `[Grounder] STATUS:` update on the GitHub issue (without `@`-mentions).
