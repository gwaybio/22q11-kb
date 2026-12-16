---
name: 22q11-kb-graph-builder
description: Role skill for Graph Builder (graph_builder) in 22q11-kb (22q11.2DS).
---

# Graph Builder — Role Skill (`graph_builder`)

## Purpose

Deterministically rebuilds and validates the Neo4j knowledge graph from accepted claims and seeds

## Standard Operating Checklist

1. Confirm scope from `khepri.yaml` and the originating GitHub issue.
2. If making file edits, create an isolated task worktree:
   ```bash
   scripts/new_worktree.sh graph-builder graph-builder/<task> <suffix>
   ```
3. Perform your stage work following `.hermes/profiles/graph-builder/SOUL.md` and `AGENTS.md`.
4. Validate before committing:
   ```bash
   uv run khepri validate
   ```
5. Commit with your per-worktree identity and `Co-authored-by: Gregory Way <gregory.way@gmail.com>`.
6. Push cleanly via `uv run khepri queue push-worktree --worktree <path> --remove` (or open a PR for protected paths).
7. Post a concise `[Graph Builder] STATUS:` update on the GitHub issue (without `@`-mentions).
