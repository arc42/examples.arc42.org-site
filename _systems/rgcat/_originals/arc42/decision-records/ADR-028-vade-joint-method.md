# ADR-028: VaDE Through One Top-Level Joint Method

- Date: `2026-03-28`
- Status: accepted
- Decision: Add VaDE as a first-class coupled deep-clustering workflow behind one top-level `joint_method` switch instead of requiring separate method selection in both `representation` and `clustering`.

VaDE combines representation learning and clustering more tightly than the existing staged methods, but the surrounding pipeline still benefits from stable stage boundaries. The chosen integration therefore activates VaDE through one global switch, while keeping the downstream contract unchanged: the representation step still returns an embedding, metrics, and an inverse-transform-capable model object, and the clustering step still returns one standardized clustering result structure. This keeps configuration clearer, avoids duplicated method selection, and lets evaluation, coverage, gap detection, geometry suggestion, plotting, and run-artifact generation continue to work through the same orchestration model.
