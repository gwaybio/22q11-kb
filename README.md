<p align="center">
  <img src="docs/logo.png" alt="22q11-kb logo" width="160" />
</p>

# 22q11-kb

An agentic AI knowledge base compiling the primary biomedical literature of 22q11.2 deletion syndrome (DiGeorge / velocardiofacial syndrome) — spanning conotruncal cardiac development, thymic/immune and parathyroid biology, craniofacial morphogenesis, and neurodevelopmental/psychiatric mechanisms — into an evidence-graded, Biolink-compatible knowledge graph.

<!-- STATS_START -->
| 🧬 Accepted claims | 🔗 Unique triples | ⏳ Pending claims | 📄 Papers processed | 🕐 Updated |
|:-----------------:|:-----------------:|:-----------------:|:-------------------:|:----------:|
| 10304 | 1363 | 0 | 1144 (~19.5%) | 2027-01-02 UTC |
<!-- STATS_END -->

Papers processed is also shown as an approximate share of the PubMed literature for this disease (the NCBI count for `disease.pubmed_query` in `khepri.yaml`, cached in `literature/pubmed_total.json` and refreshed every 30 days).

> **What is a claim vs. a triple?**
> - A **claim** is a single falsifiable scientific finding extracted from one paper — complete with a verbatim quote, publication date, ECO evidence type, experimental context, and strength grade (`claims/accepted/C####.json`).
> - A **triple** is a standardized `(subject, predicate, object, polarity)` relationship grounded to canonical ontology CURIEs (e.g., `NCBIGene`, `UniProtKB`, `MONDO`, `HP`, `CHEBI`) so multiple independent claims coalesce onto one traversable knowledge graph edge.

## Mission: Compiling 22q11.2DS Biology into a Traversable Knowledge Graph

Biomedical knowledge about **22q11.2 deletion syndrome** is scattered across decades of clinical reports,
molecular assays, model-organism studies, and therapeutic trials. Core genes in scope include `TBX1`, `DGCR8`, `COMT`, `CRKL`, `HIRA`, `PRODH`, `RANBP1`, `SNAP29`, `TXNRD2`, `ZDHHC8`. `22q11-kb`
compiles those primary findings into a version-controlled, evidence-graded, queryable knowledge
graph where every edge traces back to verbatim published evidence.

## Why Now

Manual literature curation cannot keep pace with biomedical publishing, while naive LLM summaries
hallucinate citations and flatten experimental context. Agentic AI — paired with strict schema
contracts, deterministic ontology grounding, adversarial verification, and Git-backed provenance —
makes continuous, auditable compilation of an entire disease literature tractable for the first time.

## How the Harness Works

`22q11-kb` is powered by **[Khepri-KB](https://github.com/gwaybio/khepri-kb)** and uses
GitHub issues, isolated git worktrees, and CI validators as a formal engineering harness:

![22q11-kb Khepri-KB multi-agent workflow overview](docs/workflow_overview.png)
*`22q11-kb` runs this 10-agent Khepri-KB harness (reference architecture shown from the flagship [nf1-swarm](https://github.com/gwaybio/nf1-swarm) deployment).*

1. **FETA two-stage extraction & grounding:** **Extractor** extracts falsifiable claims with
   verbatim `source_quote`s; **Grounder** grounds entities to Biolink / [RTX-KG2](https://doi.org/10.1186/s12859-022-04932-3)
   ontology CURIEs.
2. **Adversarial verification & curation:** **Verifier** audits flagged claims read-only against
   primary sources; **Curator** assigns permanent `C####` (accepted) or `R####` (rejected) IDs.
3. **Deterministic graph construction:** **Graph Builder** rebuilds the LadybugDB (embedded, single-file) graph
   from `claims/accepted/` and `assertions/accepted/` so JSON files remain the sole source of truth.
4. **Second-order Assertions & Question QC:** **Statistician** synthesizes accepted claims into
   scoped, verdict-graded Assertions (`established`, `supported`, `conflicting`, `refuted`,
   `insufficient`), and **Assertion Curator** independently curates them.

### Assertions

<!-- ASSERTION_STATS_START -->
#### Questions & Assertions

| 📚 Papers Mined | ❓ Questions (ready / raw) | ✅ Accepted Assertions | ⏳ Pending Assertions | 🚫 Rejected Assertions |
|:---------------:|:--------------------------:|:----------------------:|:---------------------:|:----------------------:|
| 0 | 0 (0 / 0) | 0 | 0 | 0 |

#### Assertion Verdicts

| ✅ Established | 📈 Supported | ⚖️ Conflicting | ❌ Refuted | 🔍 Insufficient (Gaps) | 📊 Total |
|:--------------:|:------------:|:--------------:|:----------:|:----------------------:|:--------:|
| 0 | 0 | 0 | 0 | 0 | 0 |
<!-- ASSERTION_STATS_END -->

## Knowledge Graph

### Graph stats

<!-- GRAPH_STATS_START -->
| 🕸️ Total nodes | 🧪 Biological entities | 🔀 Total edges | 🧭 Typed biological edges | 🔖 Entity links |
|:--------------:|:----------------------:|:--------------:|:-------------------------:|:---------------:|
| 16457 | 5010 | 45617 | 1363 | 33950 |
<!-- GRAPH_STATS_END -->

- **Nodes** are claims, publications and biological entities; **entities** are the grounded genes, variants, phenotypes, diseases, chemicals, cell types and so on.
- **Typed biological edges** are the entity-to-entity relationships that claims support; **entity links** connect each claim to the entities it mentions.

![22q11-kb Biological Entity Network](docs/graph_hairball.png)

![22q11-kb Knowledge Graph Composition](docs/graph_composition.png)

Computed from the deterministic graph plan (accepted claims plus seeds), so the figures match either graph backend.

## Agent Roster

All agent roles are configured declaratively in [`khepri.yaml`](khepri.yaml) (and can be renamed at
any time via `khepri init . --refresh`):

| Agent | Role | Responsibility |
|---|---|---|
| **Orchestrator** (`orchestrator`) | `orchestrator` | Owns the GitHub issue board, routes work across stages, and audits pipeline state |
| **Extractor** (`extractor`) | `extractor` | Reads primary literature and extracts falsifiable claims with verbatim quotes (FETA Stage 1) |
| **Grounder** (`grounder`) | `grounder` | Grounds extracted entities and triples to canonical ontology CURIEs via RTX-KG2/OLS4/SRI (FETA Stage 2) |
| **Verifier** (`verifier`) | `verifier` | Independently fact-checks flagged claims against tables, figures, scans, and errata (read-only) |
| **Curator** (`curator`) | `curator` | Performs PI-level accept/reject curation (C####+ / R####+) and schema rulings |
| **Statistician** (`statistician`) | `statistician` | Derives evidence-graded Assertions with scope and categorical verdicts from accepted claims |
| **Assertion Curator** (`assertion-curator`) | `assertion_curator` | Independently curates derived Assertions (accept, return, reject, deduplicate) |
| **Graph Builder** (`graph-builder`) | `graph_builder` | Deterministically rebuilds and validates the LadybugDB knowledge graph from accepted claims, assertions, and seeds |
| **Infra Engineer** (`infra-engineer`) | `infra_engineer` | Maintains claim validators, lookup utilities, seeds, and local databases |
| **DevOps** (`devops`) | `devops` | Maintains GitHub Actions workflows, hooks, stats/Pages automation, and agent harness PRs |

## Literature Coverage

Once papers are processed, `uv run khepri plots` (and `.github/workflows/update-stats.yml`)
automatically regenerates three live corpus figures in `literature/`:

- `literature/papers_by_year_cdf.png` — Cumulative publication history across time and disease milestones.
- `literature/papers_by_field_cdf.png` — Two-panel breakdown by NIH iCite translational domain and OpenAlex primary subfield.
- `literature/papers_by_access_stacked.png` — 5-year Open Access (PMC) vs. paywalled literature coverage.

### Corpus health and scope drift

![22q11-kb Scope Drift Health Check](docs/scope_drift.png)

Each processed paper is classified as core 22q11.2DS, overlap, or drift using the `disease.scope_drift` vocabulary in `khepri.yaml`. The figure flags any 100-paper window where drift exceeds 15.0%.

## Quickstart

```bash
# Install dependencies (including Khepri-KB runtime)
uv sync --extra dev --extra docs

# Verify harness health
uv run khepri doctor

# Seed initial PubMed IDs into the GitHub issue queue
uv run khepri seed --pmids 12345678 --dry-run

# Validate claims, refresh README stats, regenerate plots, and build GitHub Pages
uv run khepri validate
uv run khepri stats
uv run khepri plots
uv run khepri pages
```

Coordinated by **Orchestrator** under the scientific governance of **Gregory Way** (`@gwaybio`).
