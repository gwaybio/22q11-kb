"""Antigravity `run_workflow` claim pipeline for 22q11-kb (22q11.2DS).

Pipeline per paper:
    Extractor (extract) -> Grounder (ground) -> [Verifier (verify)] -> Curator (curate)

Note: Hard-stopped before Graph Builder / live Neo4j graph writes by default.
Run `khepri build-graph --apply` after auditing accepted claims.

Verifier outputs structured `supported_ids`, `contradicted_ids`, and `unresolved_ids`
so clean sibling claims proceed to Curator without being blocked by a single
contradicted claim.
"""
from __future__ import annotations

import json
import uuid
from pathlib import Path

from khepri.config import load_config

REPO = Path.cwd().resolve()
CFG = load_config(REPO)

EXTRACTOR = CFG.agent("extractor")
GROUNDER = CFG.agent("grounder")
VERIFIER = CFG.agent("verifier")
CURATOR = CFG.agent("curator")

EXTRACTOR_SCHEMA = {
    "type": "object",
    "properties": {
        "status": {"type": "string", "enum": ["extracted", "blocked", "already_processed"]},
        "pmid": {"type": "string"},
        "paper_citation": {"type": "string"},
        "pending_ids": {"type": "array", "items": {"type": "string"}},
        "cited_primary_pmids": {"type": "array", "items": {"type": "string"}},
        "worktree": {"type": "string"},
        "notes": {"type": "string"},
    },
    "required": ["status", "pmid", "pending_ids"],
}

GROUNDER_SCHEMA = {
    "type": "object",
    "properties": {
        "status": {"type": "string", "enum": ["grounded", "blocked"]},
        "grounded_ids": {"type": "array", "items": {"type": "string"}},
        "flagged_for_verification": {"type": "array", "items": {"type": "string"}},
        "worktree": {"type": "string"},
        "notes": {"type": "string"},
    },
    "required": ["status", "grounded_ids"],
}

VERIFIER_SCHEMA = {
    "type": "object",
    "properties": {
        "status": {"type": "string", "enum": ["verified", "mixed", "contradicted", "skipped"]},
        "supported_ids": {"type": "array", "items": {"type": "string"}},
        "contradicted_ids": {"type": "array", "items": {"type": "string"}},
        "unresolved_ids": {"type": "array", "items": {"type": "string"}},
        "notes": {"type": "string"},
    },
    "required": ["status", "supported_ids", "contradicted_ids", "unresolved_ids"],
}

CURATOR_SCHEMA = {
    "type": "object",
    "properties": {
        "status": {"type": "string", "enum": ["curated", "blocked"]},
        "accepted_ids": {"type": "array", "items": {"type": "string"}},
        "rejected_ids": {"type": "array", "items": {"type": "string"}},
        "held_ids": {"type": "array", "items": {"type": "string"}},
        "worktree": {"type": "string"},
        "notes": {"type": "string"},
    },
    "required": ["status", "accepted_ids", "rejected_ids"],
}


def run_single_paper(item: dict) -> dict:
    issue_num = item["issue_number"]
    pmid = item["pmid"]
    include_verifier = bool(args.get("include_verifier", CFG.project.include_verifier))

    # Stage 1: Extractor
    ext_res = agent(
        role=f"{EXTRACTOR.name} (Issue #{issue_num})",
        prompt=(
            f"Act as {EXTRACTOR.name} (`.hermes/profiles/{EXTRACTOR.handle}/SOUL.md`, "
            f"role skill `.hermes/agentic_harness/skills/role_skills/{EXTRACTOR.handle}/SKILL.md`).\n"
            f"Process issue #{issue_num} (PMID:{pmid}) in an isolated worktree created via "
            f"`scripts/new_worktree.sh {EXTRACTOR.handle} {EXTRACTOR.handle}/i{issue_num} i{issue_num}`.\n"
            f"Validate with `uv run khepri validate`, commit with PI trailer, and return JSON."
        ),
        output_schema=EXTRACTOR_SCHEMA,
    )
    if ext_res.get("status") != "extracted" or not ext_res.get("pending_ids"):
        return {"issue_number": issue_num, "pmid": pmid, "stage": "extractor", "result": ext_res}

    call_tool(
        "run_command",
        CommandLine=(
            f"uv run khepri queue push-worktree --worktree {ext_res['worktree']} --remove "
            f"--record-paper {json.dumps(ext_res.get('paper_citation', f'PMID:{pmid}'))} "
            f"--record-pmid {pmid} --record-claim-count {len(ext_res['pending_ids'])}"
        ),
        WaitMsBeforeAsync=10000,
        toolSummary=f"Push {EXTRACTOR.name} worktree for #{issue_num}",
    )

    # Stage 2: Grounder
    gnd_res = agent(
        role=f"{GROUNDER.name} (Issue #{issue_num})",
        prompt=(
            f"Act as {GROUNDER.name} (`.hermes/profiles/{GROUNDER.handle}/SOUL.md`).\n"
            f"Ground pending claims {ext_res['pending_ids']} for issue #{issue_num} (PMID:{pmid}) "
            f"in a new worktree (`scripts/new_worktree.sh {GROUNDER.handle} {GROUNDER.handle}/i{issue_num} i{issue_num}`).\n"
            f"Validate with `uv run khepri validate`, commit with PI trailer, and return JSON."
        ),
        output_schema=GROUNDER_SCHEMA,
    )
    if gnd_res.get("status") != "grounded":
        return {"issue_number": issue_num, "pmid": pmid, "stage": "grounder", "result": gnd_res}

    call_tool(
        "run_command",
        CommandLine=f"uv run khepri queue push-worktree --worktree {gnd_res['worktree']} --remove",
        WaitMsBeforeAsync=10000,
        toolSummary=f"Push {GROUNDER.name} worktree for #{issue_num}",
    )

    # Stage 3: Optional read-only Verifier
    curate_ids = list(gnd_res["grounded_ids"])
    held_ids: list[str] = []
    if include_verifier:
        ver_res = agent(
            role=f"{VERIFIER.name} (Issue #{issue_num})",
            prompt=(
                f"Act as {VERIFIER.name} (read-only; `.hermes/profiles/{VERIFIER.handle}/SOUL.md`).\n"
                f"Audit grounded claims {gnd_res['grounded_ids']} for issue #{issue_num} (PMID:{pmid}).\n"
                f"Partition claim IDs into `supported_ids`, `contradicted_ids`, and `unresolved_ids`."
            ),
            output_schema=VERIFIER_SCHEMA,
        )
        curate_ids = list(ver_res.get("supported_ids") or [])
        held_ids = list(ver_res.get("contradicted_ids") or []) + list(ver_res.get("unresolved_ids") or [])
        if not curate_ids:
            return {
                "issue_number": issue_num,
                "pmid": pmid,
                "stage": "verifier_held",
                "held_ids": held_ids,
                "result": ver_res,
            }

    # Stage 4: Curator (only clean / supported claims proceed; contradicted/unresolved remain held)
    cur_res = agent(
        role=f"{CURATOR.name} (Issue #{issue_num})",
        prompt=(
            f"Act as {CURATOR.name} (`.hermes/profiles/{CURATOR.handle}/SOUL.md`).\n"
            f"Curate claims {curate_ids} for issue #{issue_num} (PMID:{pmid}) in a new worktree "
            f"(`scripts/new_worktree.sh {CURATOR.handle} {CURATOR.handle}/i{issue_num} i{issue_num}`).\n"
            f"Leave any held IDs ({held_ids}) untouched for human review. Validate and commit."
        ),
        output_schema=CURATOR_SCHEMA,
    )
    if cur_res.get("status") == "curated" and cur_res.get("worktree"):
        call_tool(
            "run_command",
            CommandLine=f"uv run khepri queue push-worktree --worktree {cur_res['worktree']} --remove",
            WaitMsBeforeAsync=10000,
            toolSummary=f"Push {CURATOR.name} worktree for #{issue_num}",
        )
    return {
        "issue_number": issue_num,
        "pmid": pmid,
        "stage": "completed_through_curator",
        "accepted_ids": cur_res.get("accepted_ids", []),
        "rejected_ids": cur_res.get("rejected_ids", []),
        "held_ids": held_ids + cur_res.get("held_ids", []),
    }


def main() -> None:
    max_papers = int(args.get("max_papers", 10))
    concurrency = int(args.get("concurrency", CFG.project.default_concurrency))
    oa_only = bool(args.get("oa_only", CFG.project.oa_only))
    explicit_issues = args.get("issues") or []

    cmd = ["uv", "run", "khepri", "queue", "list-ready", "--limit", str(max_papers)]
    if not oa_only:
        cmd.append("--include-non-oa")
    if explicit_issues:
        cmd.append("--issues")
        cmd.extend(str(i) for i in explicit_issues)

    listed = call_tool(
        "run_command",
        CommandLine=" ".join(cmd),
        WaitMsBeforeAsync=10000,
        toolSummary="List ready paper issues",
    )
    items = json.loads(listed["output"])
    run_id = uuid.uuid4().hex[:10]
    results = parallel(
        [lambda it=it: run_single_paper(it) for it in items],
        max_concurrency=concurrency,
    )
    finish(
        {
            "run_id": run_id,
            "papers_attempted": len(items),
            "results": results,
        }
    )


main()
