# Khepri-KB Personas & Swarm Rules — 22q11-kb

Canonical agent definitions live in `khepri.yaml`, `AGENTS.md`, and `.hermes/`.
Always read the live files in `.hermes/` rather than duplicating personas here.

## Configured Personas

| Handle | Name (Role) | Soul (`SOUL.md`) | Role Skill |
|---|---|---|---|
| `orchestrator` | Orchestrator (orchestrator) | `.hermes/profiles/orchestrator/SOUL.md` | `22q11-kb-orchestrator` |
| `extractor` | Extractor (extractor) | `.hermes/profiles/extractor/SOUL.md` | `22q11-kb-extractor` |
| `grounder` | Grounder (grounder) | `.hermes/profiles/grounder/SOUL.md` | `22q11-kb-grounder` |
| `verifier` | Verifier (verifier) | `.hermes/profiles/verifier/SOUL.md` | `22q11-kb-verifier` |
| `curator` | Curator (curator) | `.hermes/profiles/curator/SOUL.md` | `22q11-kb-curator` |
| `statistician` | Statistician (statistician) | `.hermes/profiles/statistician/SOUL.md` | `22q11-kb-statistician` |
| `graph-builder` | Graph Builder (graph_builder) | `.hermes/profiles/graph-builder/SOUL.md` | `22q11-kb-graph-builder` |
| `infra-engineer` | Infra Engineer (infra_engineer) | `.hermes/profiles/infra-engineer/SOUL.md` | `22q11-kb-infra-engineer` |
| `devops` | DevOps (devops) | `.hermes/profiles/devops/SOUL.md` | `22q11-kb-devops` |

## Running as a Single Persona

1. Read `.hermes/profiles/<handle>/SOUL.md` and load its role skill.
2. Follow `AGENTS.md`: use `uv run ...`, respect PR-only governance/harness paths, and isolate writes in a task worktree via `scripts/new_worktree.sh <handle> <branch> [suffix]`.
3. Every bot commit must carry `Co-authored-by: Gregory Way <gregory.way@gmail.com>` and never use `--no-verify`.
4. Never `@`-tag people or agents in GitHub issues or comments.

## Orchestrating the Swarm

- Run as `orchestrator` (Orchestrator) to coordinate multi-paper pipelines via `scripts/workflows/claim_pipeline.py` or subagent dispatch.
- Keep `khepri.yaml` as the single source of truth; if you rename any agent in `khepri.yaml`, re-run `khepri init . --refresh` to regenerate profiles, skills, hooks, and schema enums consistently.
