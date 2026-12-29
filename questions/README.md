# Scientific Question Backlog (`questions/`)

`questions/backlog.jsonl` is the git-native, schema-validated backlog of open scientific questions for **22q11.2 deletion syndrome (22q11.2DS)**.

## Pipeline

1. **Mining (Extractor):** Extracts open questions from paper Discussion/Conclusion sections (or `[QUESTION]` GitHub issues) as `status: "raw"` rows with verbatim `discussion_quote` provenance.
2. **Question QC (Grounder):** Grounds `target_entities` to ontology CURIEs, deduplicates near-duplicates (`status: "merged"` with `merged_sources`), splits compound questions, drops fluff, and computes corpus readiness (`corpus_claim_count`, `corpus_pmid_count`) to promote rows to `status: "ready"`.
3. **Assertion Synthesis (Statistician -> Assertion Curator):** Ready questions with sufficient corpus support enter the Assertion pipeline (`assertions/pending/` -> `assertions/accepted/<verdict>/A####.json`).

## Validation & CLI

```bash
uv run khepri questions validate-backlog
uv run khepri questions score-readiness
```
