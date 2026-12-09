# ADR-008: Evaluation Module Boundary

- Status: Accepted
- Date: 2026-03-01
- Decision: Introduce a minimal M4 evaluation step that only evaluates the finalized pipeline outputs and does not rerun representation or clustering.

M4 receives finalized artifacts (`X_original`, reduced representation used for clustering, labels, centroids, and metadata) and computes aggregate, structure, compactness, and separation metrics in one structured result object. Representation remains responsible for representation-specific metrics (for example explained variance), and clustering remains responsible for clustering-run metrics and artifacts (for example inertia, labels, centroids). This separation keeps module responsibilities clear, avoids duplicate computation, and preserves reproducibility.
