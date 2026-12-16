# Agent Protocol — 22q11-kb

## Mission

Compile the known history of **22q11.2 deletion syndrome** (`22q11.2DS`) biology and clinical
outcomes into a rigorous, traversable, evidence-graded knowledge graph. Every claim is falsifiable,
traceable to a verbatim source quote, and graded by the strength of its evidence.

Your role, rules, and skills live in `.hermes/profiles/<handle>/SOUL.md`.

## The Claim Path

A claim moves from paper to graph: **Extractor** extracts it, **Grounder** grounds it to ontology
CURIEs, **Verifier** audits it when needed, **Curator** accepts or rejects it, **Graph Builder**
builds the Neo4j graph deterministically, and **Statistician** scores confidence as independent
evidence accumulates. **Orchestrator** coordinates routing; **Gregory Way** is the human PI.

Claims live in `claims/pending/`, `claims/accepted/`, and `claims/rejected/`. `claims/schema.json`
and `scientific-governance/claim-validation-harness/claim_validator.py` define a valid claim.

## Worktrees & Shared Checkout

Work in a dedicated git worktree, one per task:

```bash
scripts/new_worktree.sh <handle> <branch> [suffix]
```

Never switch branches, pull, or edit files directly in the shared checkout.

## Pushing & Protected Paths

- Push branches with a full refspec: `git push origin <branch>:<branch>`.
- Changes to the **agent harness** (`khepri.yaml`, `AGENTS.md`, `.agents/`, `.hermes/`) and
  **scientific governance** (`scientific-governance/scientific-claim-rules/`,
  `scientific-governance/claim-validation-harness/`, `scientific-governance/approved-graph-snapshots/`,
  `claims/schema.json`, `DESIGN.md`, `.github/CODEOWNERS`) MUST reach `main` through a pull request.
- Claims, literature logs, stats, and non-governance tooling may be pushed via
  `uv run khepri queue push-worktree --worktree <path> --remove`.
- Never force-push and never use `--no-verify` on a bot commit.

## Commits & Identity

Every bot commit uses your per-worktree identity (`<Name> (22q11-kb) <handle@22q11-kb.bot>`)
and includes the trailer:

```text
Co-authored-by: Gregory Way <gregory.way@gmail.com>
```

Never run plain `git config user.name` or `git config user.email` — all worktrees share `.git/config`.

## Issues & Comments

- Comment on the originating paper issue at each stage starting with `[AgentName]` and using
  `STATUS:`, `BLOCKER:`, or `QUESTION:`.
- Never `@`-tag people or agents in issues or PRs.

## Neo4j & Python Environment

- Neo4j URI `bolt://localhost:7687`, user `neo4j`. Password comes strictly from
  `NEO4J_PASSWORD` (never hardcoded, no fallback).
- Always run Python through `uv run ...` (never bare `python3`).
