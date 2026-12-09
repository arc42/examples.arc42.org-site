# ADR-003: Data Artifact Versioning Policy

- Status: Accepted
- Date: 2026-02-27
- Decision: Do not version database extracts, derived sample datasets, or large runtime artifacts in Git; keep `data/`, `runs/`, and `artifacts/` local-only except for explicitly synthetic test fixtures.

Repository history should contain code, documentation, and synthetic test fixtures, not real or derived database content. This keeps pushes reliable, avoids publishing restricted data, and preserves repository hygiene for reproducible development.

The Roboforming database used in the thesis experiments is proprietary and is not versioned in this repository. Derived database subsets and experiment extracts are excluded from both the current public tree and the public Git history. For FAIRness and reproducibility, the repository publishes the software, configuration structure, architecture documentation, and synthetic loader fixtures; access to the restricted research database can only be requested from Jan Schäfer at `schaefer@lps.ruhr-uni-bochum.de` and remains subject to LPS/Ruhr University Bochum approval and applicable data-use conditions.
