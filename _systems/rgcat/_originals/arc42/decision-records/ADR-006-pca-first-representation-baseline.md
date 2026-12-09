# ADR-006: PCA First Representation Baseline

- Status: Accepted
- Date: 2026-02-28
- Decision: Start representation work with a simple PCA baseline before introducing VAE.

For early testing, PCA provides a fast and interpretable representation path with clear explained-variance metrics. The number of PCA output components is config-driven (`representation.pca_components`, currently set to `75` for inspection), while the explained-variance plot display range is separately config-driven (`representation.explained_variance_plot_components`, currently `3`) to keep the plot readable.
