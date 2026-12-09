# ADR-020: Configurable Gap Analysis Workflows

- Status: Accepted
- Date: 2026-03-16
- Decision: Generalize gap analysis from a fixed latent-space baseline into a configurable embedding/geometry workflow with selectable sampling, reference targets, distance metrics, and an optional two-step selection path with iterative step-1 saturation.

Gap detection now uses method-agnostic `embedding` terminology and extends the [ADR-010](./ADR-010-latent-knn-gap-detector-baseline.md) baseline with configurable sampling (`"bounding_box"` or `"gaussian"`), configurable reference targets (all embedding points, embedding medoids, embedding centroids, all real-geometry points, and real-geometry medoids), configurable distance metrics (Euclidean, cosine, Pearson), and an optional nested `two_step` workflow aligned with the reference notebook. Single-step candidate selection remains greedy so selected gaps act as added references, while two-step now resamples iteratively and saturates the step-1 reference set after each selected candidate. Candidate records expose both the nearest original reference and the nearest effective reference, and plot saving is limited to figures created in the current plot context so run artifacts stay correctly named.
