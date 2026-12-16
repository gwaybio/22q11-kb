---
name: 22q11-kb-extractor
description: Role skill for Extractor (extractor) in 22q11-kb (22q11.2DS).
---

# Extractor — Role Skill (`extractor`)

## Purpose

Reads primary literature and extracts falsifiable claims with verbatim quotes (FETA Stage 1)

## Standard Operating Checklist

1. Confirm scope from `khepri.yaml` and the originating GitHub issue.
2. If making file edits, create an isolated task worktree:
   ```bash
   scripts/new_worktree.sh extractor extractor/<task> <suffix>
   ```
3. Perform your stage work following `.hermes/profiles/extractor/SOUL.md` and `AGENTS.md`.
4. Validate before committing:
   ```bash
   uv run khepri validate
   ```
5. Commit with your per-worktree identity and `Co-authored-by: Gregory Way <gregory.way@gmail.com>`.
6. Push cleanly via `uv run khepri queue push-worktree --worktree <path> --remove` (or open a PR for protected paths).
7. Post a concise `[Extractor] STATUS:` update on the GitHub issue (without `@`-mentions).
