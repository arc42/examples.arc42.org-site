# 09. Architectural Decisions

The detailed architectural decisions of `rgcat` are documented in the ADR collection under `docs/arc42/decision-records/`. This section does not repeat those records in full. Instead, it summarizes the main decision areas and points to the relevant ADRs.

## Decision Overview

| Decision area | Why it matters | Relevant ADRs |
| --- | --- | --- |
| Pipeline orchestration and module boundaries | `rgcat` is structured around a centralized runner and clearly separated stage modules so that orchestration, analysis logic, and reporting do not collapse into one large implementation block. | `ADR-017`, `ADR-018`, `ADR-020`, `ADR-023` |
| Reproducibility and run artifacts | The toolkit is intended for repeatable method comparison and follow-up research work, so timing, run metadata, saved artifacts, and browser-readable run summaries are treated as architectural concerns rather than optional extras. | `ADR-003`, `ADR-012`, `ADR-013`, `ADR-035` |
| Repository structure and publishability | The repository root and the project root were unified so that setup, documentation, licensing, and publication follow a standard project layout instead of a wrapper-directory layout. | `ADR-027` |
| Joint deep clustering | VaDE is integrated through one top-level switch so the pipeline can support coupled representation-and-clustering behavior without breaking the stable downstream interfaces used by evaluation, coverage, and gap analysis. | `ADR-028` |
| Data ingestion and validation baseline | Early structural checks and controlled tabular loading reduce downstream failure risk and keep the pipeline usable across datasets with similar geometry schemas, including packed flat-vector representations and numeric context features. | `ADR-001`, `ADR-002`, `ADR-004`, `ADR-014`, `ADR-015`, `ADR-033`, `ADR-034` |
| Representation strategy | The representation layer was designed to support both a simple baseline and learned latent-space workflows behind one common pipeline boundary, including Optuna-backed tuning paths that still select one final checkpoint per study. | `ADR-006`, `ADR-017`, `ADR-024`, `ADR-025`, `ADR-029`, `ADR-030`, `ADR-031` |
| Clustering, evaluation, and coverage | These stages are kept modular and configurable so that structure analysis can evolve without changing the rest of the pipeline. The analytical extension evaluation adds a reproducible posthoc before/after comparison without retraining representation models, plus final controls for ranked gap budgets and reconstructed-feature isolation. | `ADR-007`, `ADR-008`, `ADR-009`, `ADR-018`, `ADR-019`, `ADR-032`, `ADR-036` |
| Gap analysis and reconstruction boundaries | Gap detection and geometry reconstruction are central to the toolkit contribution, so their workflow options and safety boundaries are explicitly documented as architectural decisions. | `ADR-010`, `ADR-011`, `ADR-020`, `ADR-021` |
| Visualization consistency | Plots are part of the research output, so plotting responsibilities and style conventions were standardized instead of being left scattered across modules. | `ADR-022`, `ADR-026` |

## ADR Collection

The ADR collection is the authoritative source for the full decision rationale. It is maintained in:

- `docs/arc42/decision-records/README.md`
- `docs/arc42/decision-records/ADR-*.md`

The most important point is that the architecture was not shaped by one single design decision, but by a sequence of explicit decisions around modularity, reproducibility, and configurable workflows.
