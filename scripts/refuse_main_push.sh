#!/usr/bin/env bash
# pre-push hook: refuse direct pushes to main touching agent harness or scientific governance.
# Those paths must reach main via a pull request reviewed by @gwaybio.
# PI-approved override: KHEPRI_ALLOW_MAIN_PUSH=1 git push origin main
set -u
input="$(cat)"
HARNESS_RE='^(khepri\.yaml$|AGENTS\.md$|\.agents/|\.hermes/|DESIGN\.md$|\.github/CODEOWNERS$|claims/schema\.json$|assertions/schema\.json$|scientific-governance/(scientific-claim-rules|claim-validation-harness|approved-graph-snapshots)/)'
ZERO=0000000000000000000000000000000000000000
refused=()
while read -r local_ref local_sha remote_ref remote_sha; do
  [[ "${remote_ref:-}" == refs/heads/main ]] || continue
  if [[ "$local_sha" == "$ZERO" ]]; then refused+=("(delete) -> $remote_ref: deleting main"); continue; fi
  if [[ "$remote_sha" == "$ZERO" ]]; then continue; fi
  if ! touched="$(git diff --name-only --no-renames "$remote_sha" "$local_sha" 2>/dev/null)"; then
    refused+=("$local_ref -> $remote_ref: cannot compare with remote main (fetch first)"); continue
  fi
  hit="$(grep -E "$HARNESS_RE" <<<"$touched" | head -3 | tr '\n' ' ')" || true
  [[ -n "$hit" ]] && refused+=("$local_ref -> $remote_ref: changes protected harness/governance: $hit")
done <<<"$input"

run_local() {
  local l; l="$(dirname "$0")/pre-push.local"
  [[ -x "$l" ]] || return 0
  printf '%s\n' "$input" | "$l" "$@"
}

[[ ${#refused[@]} -eq 0 ]] && { run_local "$@"; exit $?; }
if [[ "${KHEPRI_ALLOW_MAIN_PUSH:-}" == "1" ]]; then
  echo "pre-push: KHEPRI_ALLOW_MAIN_PUSH=1, allowing: ${refused[*]}" >&2
  run_local "$@"; exit $?
fi
{
  echo ""
  echo "ERROR: this push would update main on '${1:-origin}': ${refused[*]}"
  echo ""
  echo "  Changes to khepri.yaml, AGENTS.md, .agents/, .hermes/, DESIGN.md, .github/CODEOWNERS,"
  echo "  claims/schema.json, assertions/schema.json, and scientific-governance/ must reach main via a pull request."
  echo "  Push your feature branch instead: git push origin <branch>:<branch>"
  echo "  PI-approved override: KHEPRI_ALLOW_MAIN_PUSH=1 git push origin main"
} >&2
exit 1
