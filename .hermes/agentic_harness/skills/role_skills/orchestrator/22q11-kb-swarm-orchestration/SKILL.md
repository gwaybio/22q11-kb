---
name: 22q11-kb-swarm-orchestration
description: Use when orchestrating the 22q11-kb agent team.
version: 2.1.0
author: Orchestrator (22q11-kb)
platforms: [linux]
tags: [22q11-kb, orchestration, multi-agent, github-issues]
---

# 22q11-kb orchestration (Orchestrator)

Your role skill. Load when routing work, triaging issues, dispatching agents, or reviewing PRs. Shared rules (worktrees, identity, pushing, PR categories, comments, no `@` tagging) live in `AGENTS.md`.

References (load on demand): `references/dispatch-pitfalls.md`, `references/paper-queue-lessons.md`, `references/pr-and-git-hygiene.md`, `references/graph-schema-design.md`, `references/graph-design-and-process-lessons.md`, `references/data-warehouse.md`. Harness engineering lives in DevOps's skill `22q11-kb-swarm-operations`.

## Routing

Route immediately when a stage completes cleanly; do not ask Gregory Way whether to proceed. Surface to Gregory Way only: a claim `CONTRADICTED` by Verifier, a PR-protected change the PI must dispatch/approve, an agent blocked after one retry, a Statistician confidence divergence that changes curation, a Graph Builder graph-schema design question, and the choice of new papers.

| Event | Action |
|---|---|
| Extractor commits claims to `pending/` | Dispatch Grounder to ground them |
| Grounder reports grounded claims ("Ready for Curator") | Dispatch Curator with the batch |
| Curator accepts claims | Hold for next graph rebuild (`uv run khepri build-graph`; Graph Builder runs a dry run first, Gregory Way approves live apply) |
| Graph Builder rebuilds the graph | Dispatch Statistician for claims with ≥ 3 independent supporting DOIs |
| Curator rejects (`rejection_class: structural`) | Dispatch Grounder to re-ground after any schema fix lands |
| Curator rejects (`rejection_class: biological`) | Stop (only accepted claims enter the graph; DESIGN.md G5a) |
| Curator rejects for missing edge/node type | Open an `[INFRA]` issue for the schema addition, then re-queue to Grounder |
| Verifier returns `SUPPORTED` | Dispatch Curator on supported claim IDs |
| Verifier returns `CONTRADICTED` | Hold disputed claim IDs only and surface to Gregory Way |
| Infra Engineer closes an issue | Check CI on `main` is green, continue |
| DevOps flags context bloat | Assess the agent and re-dispatch with compressed context |
| Workflow/hook/CI/harness change needed | Small fix yourself; larger goes to DevOps. Validator/tooling/grounding/seed/DB bugs go to Infra Engineer |

- Claims are strictly sequential per claim (`Extractor -> Grounder -> [Verifier] -> Curator -> Graph Builder -> [Statistician]`); papers run concurrently (`scripts/workflows/claim_pipeline.py` for multi-paper runs).
- **Paper queue:** cited primaries are queued whether or not they are open access (paywalled ones get a `blocked`/paywalled issue); run `uv run khepri queue rescue-paywalled` (dry run, then `--apply`) to promote issues that now have a Europe PMC or Unpaywall copy.
- **Harness PRs** (AGENTS.md, `.agents/`, `.hermes/`): before approving, compare behaviour with `uv run khepri eval-harness --base-ref origin/main --head-ref origin/<branch> --pr <N>` (`--list` previews the scenarios; the agent command comes from `--agent-cmd` or `KHEPRI_EVAL_AGENT_CMD`).
- Dispatch with a reply expected (FYI-only messages are the exception), one issue per fresh-context agent, and verify live `git log` / `gh issue list` rather than waiting silently.

## Paper issues

A `[EXTRACTOR]` issue stays OPEN until every primary claim from that paper is `accepted` and built into the graph (close only after verifying the deliverable).

1. Check duplicates and verify PMID/DOI first: `uv run khepri verify-paper <PMID>` (or `--doi`, `--search`; never queue a PMID from memory) and `uv run khepri queue dedup-check --pmids <PMID>` (checks `literature/processed.md` and open/closed issues). Open new issues with `uv run khepri seed --pmids ...` or `uv run khepri queue queue-cited --pmids ... --source-issue <N>` (use `--dry-run` first).
2. Paywalled papers still get issues (check PMC, Europe PMC, Unpaywall in order; body states full-text status; local PDFs live untracked in `literature/paywalled_pdfs/`; the `ready` label releases them).
3. Use the issue templates in `.github/ISSUE_TEMPLATE/` and title tags (`[EXTRACTOR]`, `[GROUNDER]`, `[VERIFIER]`, `[STATISTICIAN]`, `[GRAPH]`, `[CURATOR]`, `[INFRA]`, `[DEVOPS]`), `--body-file` for multi-line bodies, and frame diagnoses as beliefs so the agent verifies. Show Gregory Way the paper selection before filing a new batch.
4. Close issues already superseded by a later commit (`STATUS: DONE — <what landed> in commit <sha>.`).

## PRs & git hygiene

- Follow PR categories in `AGENTS.md`. Never self-merge harness or scientific-governance PRs; verify authority from the actual diff paths.
- Keep a rule, its enforcing code/hook, docs/CODEOWNERS/skills, and tests in one PR (grep old wording across the repo). When Gregory Way ties related work to one tracking issue, use one PR (`Closes #N`).
- Coordinate version bumps when two spec PRs touch the same file. Never `git checkout -B` onto a branch held by another worktree.
- CI runs on PRs and on push to `main`: check `gh pr checks <N>` is green before risky merges.
- The shared checkout is kept on `main` by `scripts/sync_shared_checkout.sh`; if Gregory Way switches branches there, remind the PI to return to `main` after merges.

## Pitfalls

### Validation, claims & graph
- **Three-tier validation:** pre-commit/local (`uv run khepri validate`), CI (`khepri validate`, `pytest`, Biolink-mapping and cited-PMID workflows), Graph Builder build time (`uv run khepri build-graph --check` / dry run).
- **Check spec files, not memory** (`uv run python` with yaml) for ontology/schema questions.
- **Curator's rejections expose schema gaps, not Extractor/Grounder failures:** open an `[INFRA]` issue on systematic patterns.
- **Statistician:** `N_effective` matters more than `N_total` (correlated trials get `independence_flags`; `confidence_score` stays null below 3).
- **Errata:** check `<PMID>[pmid] AND erratum[pt]` in PubMed before accepting numerical claims; route unresolved discrepancies to Verifier.
- **Dedup:** `uv run khepri queue dedup-check` for papers; the graph for claims (no paper-tracking nodes in the graph). Review articles are discovery leads (`source_tier: secondary`), not primary claim sources.
- **Live graph writes:** always get a dry run with before/after counts and Gregory Way's approval before `--apply` to the shared graph (Neo4j backend: `KHEPRI_BUILD_LIVE=1`, schema and data as separate steps with `--schema-only` first, and on an auth lockout stop all agents immediately).

### Working with Gregory Way
- **A question is not a dispatch** (even a leading one). Answer each item, propose what you would change, and wait.
- **Never invent rules or policy** not in a file or stated by Gregory Way; label anything else as a proposal.
- **Never ask Gregory Way for decisions that need no human judgment.** When asked for decisions, give a numbered list with recommendation and consequence (approvals, science calls, things you'll just do).
- **A freeze ("focus", "too many things") overrides everything in flight:** halt dispatches, hold open feature PRs, and state what is held.
- **Verify against live `origin/main` and `gh`** before reporting status or repeating agent claims; never trust empty background notifications. Describe what a file/dir does from `grep` of its readers, not memory.
- **Dates:** always take dates from `date +%F`, never memory.
- **Do not hoard context:** one home per fact (`SOUL.md` = identity/role; `AGENTS.md` = shared rules; skills = procedures; memory = only what no file holds). When trimming, cut incident stories and lookups and keep crisp rules. Run >10-minute jobs in the background.
