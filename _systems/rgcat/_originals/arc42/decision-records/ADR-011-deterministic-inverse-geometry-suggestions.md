# ADR-011: Deterministic Inverse Geometry Suggestions

- Status: Accepted
- Date: 2026-03-02
- Decision: Reconstruct gap candidates from latent space to raw 75-feature geometry deterministically via inverse PCA and inverse scaling.

The geometry suggestion baseline performs no clustering reuse, manifold filtering, or similarity pruning; it only maps selected latent gaps back to feature space and validates numeric stability. For baseline validation, the highest-ranked reconstructed candidate is visualized with a simple 3D patch-surface plot.
