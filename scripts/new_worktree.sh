#!/usr/bin/env bash
# Create a git worktree for an agent with per-worktree commit identity and hooks installed.
#
#   scripts/new_worktree.sh <agent> <branch> [suffix] [--base <ref>]
#   scripts/new_worktree.sh --identity-only <agent> [worktree-path]
set -euo pipefail
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_SRC="$SCRIPT_DIR/enforce_coauthor.sh"
PREPUSH_SRC="$SCRIPT_DIR/refuse_main_push.sh"

SLUG="22q11-kb"
BOT_DOMAIN="22q11-kb.bot"

die() { echo "new_worktree.sh: $*" >&2; exit 1; }
valid_agent() { [[ "$1" =~ ^[a-z][a-z0-9_-]*$ ]] || die "agent handle must be lowercase (got '$1')"; }
display_name() {
  local a="$1"
  echo "$(tr '[:lower:]' '[:upper:]' <<<"${a:0:1}")${a:1} (${SLUG})"
}

COMMON=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) \
  || die "run this from inside the ${SLUG} repository"

set_identity() {
  local wt="$1" agent="$2" name email
  name=$(display_name "$agent"); email="${agent}@${BOT_DOMAIN}"
  git --git-dir="$COMMON" config extensions.worktreeConfig true
  git -C "$wt" config --worktree user.name "$name"
  git -C "$wt" config --worktree user.email "$email"
  git -C "$wt" config --worktree push.default current
}

install_hook() {
  local src="$1" name="$2" marker="$3" chain="$4" dest="$COMMON/hooks/$2" tmp keep=""
  [[ -f "$src" ]] || die "hook source $src not found"
  mkdir -p "$COMMON/hooks"
  if cmp -s "$src" "$dest" 2>/dev/null; then chmod +x "$dest"; return 0; fi
  if [[ -f "$dest" ]] && ! grep -q "$marker" "$dest"; then
    [[ "$chain" == yes ]] || die "existing $name hook is not ${SLUG}'s; merge manually"
    [[ ! -e "$dest.local" ]] || die "$dest and $dest.local already exist; merge manually"
    keep="$dest.local"
  fi
  tmp="$(mktemp "$COMMON/hooks/.$name.XXXXXX")"
  cp "$src" "$tmp" && chmod +x "$tmp"
  [[ -z "$keep" ]] || mv "$dest" "$keep"
  mv -f "$tmp" "$dest"
  echo "installed $name hook -> $dest"
}

install_hooks() {
  install_hook "$HOOK_SRC" commit-msg "attribution check for the ${SLUG} bots" no
  install_hook "$PREPUSH_SRC" pre-push KHEPRI_ALLOW_MAIN_PUSH yes
  local pd
  pd=$(git --git-dir="$COMMON" config --local --get push.default 2>/dev/null || true)
  case "$pd" in
    upstream|tracking|matching)
      git --git-dir="$COMMON" config --local push.default current ;;
  esac
}

report() {
  echo "identity in $1:"
  echo "  author    $(git -C "$1" var GIT_AUTHOR_IDENT | sed -E 's/ [0-9]+ [-+][0-9]{4}$//')"
  echo "  committer $(git -C "$1" var GIT_COMMITTER_IDENT | sed -E 's/ [0-9]+ [-+][0-9]{4}$//')"
}

if [[ "${1:-}" == "--identity-only" ]]; then
  [[ $# -ge 2 && $# -le 3 ]] || die "usage: new_worktree.sh --identity-only <agent> [worktree-path]"
  agent="$2"; valid_agent "$agent"
  wt="${3:-$(git rev-parse --show-toplevel)}"
  [[ -e "$wt/.git" ]] || die "$wt is not a git worktree"
  install_hooks
  set_identity "$wt" "$agent"
  report "$wt"
  exit 0
fi

base="origin/main"; args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --base) [[ $# -ge 2 ]] || die "--base needs a ref"; base="$2"; shift 2 ;;
    -*) die "unknown option $1" ;;
    *) args+=("$1"); shift ;;
  esac
done
[[ ${#args[@]} -ge 2 && ${#args[@]} -le 3 ]] || die "usage: new_worktree.sh <agent> <branch> [suffix] [--base <ref>]"
agent="${args[0]}"; branch="${args[1]}"; suffix="${args[2]:-}"
valid_agent "$agent"
[[ "$branch" != "main" ]] || die "never create a worktree on main"

main_top=$(cd "$COMMON/.." && pwd)
path="$(dirname "$main_top")/$(basename "$main_top")-${agent}${suffix:+-$suffix}"
[[ ! -e "$path" ]] || die "$path already exists (remove it first)"

install_hooks
git --git-dir="$COMMON" fetch --quiet origin 2>/dev/null || true
git --git-dir="$COMMON" worktree add --no-track -b "$branch" "$path" "$base" >/dev/null
set_identity "$path" "$agent"
echo "worktree: $path (branch $branch from $base)"
report "$path"
