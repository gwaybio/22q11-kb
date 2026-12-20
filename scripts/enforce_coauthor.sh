#!/usr/bin/env bash
# commit-msg hook: attribution check for the 22q11-kb bots.
# Installed into the shared hooks dir by scripts/new_worktree.sh.
set -u

MSG_FILE="$1"
SLUG="22q11-kb"
BOT_DOMAIN="22q11-kb.bot"
HUMAN_EMAIL="gregory.way@gmail.com"
TRAILER="Co-authored-by: Gregory Way <${HUMAN_EMAIL}>"

# The agent runtime sets KHEPRI_AGENT=<handle> in each agent's environment (any runtime can);
# when set, the commit must be attributed to that agent.
PROFILE="$(tr '[:upper:]' '[:lower:]' <<<"${KHEPRI_AGENT:-}")"

name_of()  { sed -E 's/ <.*//' <<<"$1"; }
email_of() { sed -E 's/^[^<]*<([^>]*)>.*/\1/' <<<"$1"; }

fail() {
  {
    echo ""
    echo "ERROR: $1"
    shift
    for line in "$@"; do echo "  $line"; done
    echo ""
    echo "Fix: scripts/new_worktree.sh --identity-only ${PROFILE:-<agent>}"
  } >&2
  exit 1
}

AUTHOR_IDENT=$(git var GIT_AUTHOR_IDENT 2>/dev/null) || fail "cannot determine commit author."
COMMITTER_IDENT=$(git var GIT_COMMITTER_IDENT 2>/dev/null) || fail "cannot determine committer."

A_NAME=$(name_of "$AUTHOR_IDENT");    A_EMAIL=$(email_of "$AUTHOR_IDENT")
C_NAME=$(name_of "$COMMITTER_IDENT"); C_EMAIL=$(email_of "$COMMITTER_IDENT")

# Human exemption when no agent profile is active
if [[ -z "$PROFILE" && "$A_EMAIL" == "$HUMAN_EMAIL" && "$C_EMAIL" == "$HUMAN_EMAIL" ]]; then
  exit 0
fi

bot_ok() {
  local n="$1" e="$2"
  [[ "$n" =~ ^([A-Za-z][A-Za-z0-9_-]*)\ \(${SLUG}\)$ ]] || return 1
  local first; first="$(tr '[:upper:]' '[:lower:]' <<<"${BASH_REMATCH[1]}")"
  [[ "$e" == "${first}@${BOT_DOMAIN}" ]]
}

bot_ok "$A_NAME" "$A_EMAIL" || fail "commit author is not a ${SLUG} bot identity." \
  "author: $A_NAME <$A_EMAIL>" \
  "expected: <Name> (${SLUG}) <handle@${BOT_DOMAIN}>"
bot_ok "$C_NAME" "$C_EMAIL" || fail "committer is not a ${SLUG} bot identity." \
  "committer: $C_NAME <$C_EMAIL>"

if [[ -n "$PROFILE" ]]; then
  EXPECT_EMAIL="${PROFILE}@${BOT_DOMAIN}"
  if [[ "$C_EMAIL" != "$EXPECT_EMAIL" ]]; then
    fail "commit would be attributed to the wrong agent." \
      "profile expects: $EXPECT_EMAIL" \
      "git committer:   $C_EMAIL"
  fi
fi

grep -qF "$TRAILER" "$MSG_FILE" || {
  echo "" >&2
  echo "ERROR: missing Co-authored-by trailer." >&2
  echo "All bot commits must include:" >&2
  echo "  $TRAILER" >&2
  exit 1
}
exit 0
