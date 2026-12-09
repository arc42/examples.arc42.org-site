# ADR-017: Config-Driven Embedding Module

- Status: Accepted
- Date: 2026-03-15
- Decision: Use one `representation.embedding` module as the single boundary for dataset embedding, selected via `representation.method`, while keeping a stable downstream contract of `(embedding_df, embedding_metrics, embedding_model)`.

PCA remains available as a simple deterministic baseline, and VAE is added through the same interface with config-driven training or checkpoint loading, method-specific metrics, and method-specific plots. The embedding model must always expose `inverse_transform`, so clustering, evaluation, gap detection, and geometry reconstruction stay method-agnostic; trained VAE checkpoints are stored under `artifacts/models/vae` and never overwrite an existing file.
