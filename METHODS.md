# Methods — 22q11-kb

## Disease Scope

- **Disease:** 22q11.2 deletion syndrome (`22q11.2DS`)
- **MONDO ID:** `MONDO:0018923`
- **OMIM ID:** `OMIM:188400`
- **Core genes:** `TBX1`, `DGCR8`, `COMT`, `CRKL`, `HIRA`, `PRODH`, `RANBP1`, `SNAP29`, `TXNRD2`, `ZDHHC8`

## Multi-Agent Claim Pipeline

1. **Extraction (Extractor):** Reads full-text primary literature and writes falsifiable claims
   with verbatim `source_quote`s, `source_date`, ECO `evidence_type`, and `evidence_strength` into
   `claims/pending/pending_<hex>.json`.
2. **Ontology Grounding (Grounder):** Maps free-text biological entities to canonical Biolink /
   RTX-KG2 CURIEs (`NCBIGene`, `UniProtKB`, `MONDO`, `HP`, `CHEBI`, `REACT`, `GO`, `CL`, `UBERON`)
   and populates `semantic_triple` and `related_nodes`.
3. **Adversarial Verification (Verifier):** Read-only audit of flagged or ambiguous claims against
   source tables, figures, and errata, returning structured `supported_ids`, `contradicted_ids`, and
   `unresolved_ids`.
4. **Curation (Curator):** Assigns permanent `C####` (accepted) or `R####` (rejected) IDs and
   enforces scientific governance contracts.
5. **Deterministic Graph Build (Graph Builder):** Rebuilds the graph (Neo4j or LadybugDB) from `claims/accepted/`
   and `knowledge-graph/seeds/` via `khepri build-graph`.
6. **Confidence Scoring (Statistician):** Evaluates independent-DOI replication and publication bias
   (PET-PEESE / RoBMA-PSMA) across accumulated evidence.
