# Architecture Decision Record — 22q11-kb

This knowledge base is built on the **Khepri-KB** architecture: a Git-backed,
evidence-graded biomedical knowledge graph compiled by specialized AI agents
under human-owned scientific governance.

## Core Principles

1. **Claim files are the source of truth:** Accepted claims live in `claims/accepted/C####.json`,
   pending claims in `claims/pending/pending_<hex>.json`, and rejected claims in
   `claims/rejected/R####.json`. The knowledge graph is deterministically rebuilt from these files.
2. **FETA two-stage separation:** Extraction of falsifiable claims with verbatim `source_quote`s
   (Extractor) is strictly separated from ontology CURIE grounding
   (Grounder) so ontology lookup noise never contaminates literature reading.
3. **Dual-encoding Biolink graph:** Every accepted claim with a `semantic_triple` produces both a
   Layer-1 direct typed entity edge (coalesced by `(subject_id, predicate, object_id, result_polarity)`)
   and a Layer-2 reified `Claim` node linked via `HAS_SUBJECT`, `HAS_OBJECT`, and `EXTRACTED_FROM`.
4. **Human-owned scientific governance:** Schema, contracts, rubrics, and validators live under
   `scientific-governance/` and `claims/schema.json` and require a PR approved by
   `@gwaybio`.
5. **Auditability and attribution:** Every commit carries its agent identity and the PI co-author
   trailer (`Co-authored-by: Gregory Way <gregory.way@gmail.com>`), enforced by local git hooks.
