# ADR-024: Notebook-Aligned VAE Standard

- Status: Accepted
- Date: 2026-03-20
- Decision: Standardize RGCAT on one notebook-aligned VAE implementation and drop compatibility with earlier experimental VAE checkpoints.

The VAE path now uses the notebook-style `VAE_01` backbone and loss formulation as the only supported implementation, while legacy architecture branches and old stored checkpoints are removed. This keeps the representation module simpler, makes the default behavior easier to reason about, and aligns VAE-based clustering and gap analysis with the reference workflow more directly.
