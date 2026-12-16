#!/usr/bin/env bash
# Fast-forward the shared 22q11-kb checkout to origin/main if clean and on main.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

branch="$(git branch --show-current)"
if [[ "$branch" != "main" ]]; then
  echo "sync_shared_checkout: skipping (on branch '$branch', not 'main')" >&2
  exit 0
fi

if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
  echo "sync_shared_checkout: skipping (tracked modifications present)" >&2
  exit 0
fi

git fetch --quiet origin main
git merge --ff-only --quiet origin/main
