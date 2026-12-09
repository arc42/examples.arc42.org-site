---
title: Architecture Decisions
order: 9
---

The detailed architectural decisions of `rgcat` are documented in the ADR collection under `docs/arc42/decision-records/`. This section does not repeat those records in full. Instead, it summarizes the main decision areas and points to the relevant ADRs.

## Decision Overview

| Decision area | Why it matters | Relevant ADRs |
| --- | --- | --- |
| Pipeline orchestration and module boundaries | `rgcat` is structured around a centralized runner and clearly separated stage modules so that orchestration, analysis logic, and reporting do not collapse into one large implementation block. | [ADR-017](#adr-017), [ADR-018](#adr-018), [ADR-020](#adr-020), [ADR-023](#adr-023) |
| Reproducibility and run artifacts | The toolkit is intended for repeatable method comparison and follow-up research work, so timing, run metadata, saved artifacts, and browser-readable run summaries are treated as architectural concerns rather than optional extras. | [ADR-003](#adr-003), [ADR-012](#adr-012), [ADR-013](#adr-013), [ADR-035](#adr-035) |
| Repository structure and publishability | The repository root and the project root were unified so that setup, documentation, licensing, and publication follow a standard project layout instead of a wrapper-directory layout. | [ADR-027](#adr-027) |
| Joint deep clustering | VaDE is integrated through one top-level switch so the pipeline can support coupled representation-and-clustering behavior without breaking the stable downstream interfaces used by evaluation, coverage, and gap analysis. | [ADR-028](#adr-028) |
| Data ingestion and validation baseline | Early structural checks and controlled tabular loading reduce downstream failure risk and keep the pipeline usable across datasets with similar geometry schemas, including packed flat-vector representations and numeric context features. | [ADR-001](#adr-001), [ADR-002](#adr-002), [ADR-004](#adr-004), [ADR-014](#adr-014), [ADR-015](#adr-015), [ADR-033](#adr-033), [ADR-034](#adr-034) |
| Representation strategy | The representation layer was designed to support both a simple baseline and learned latent-space workflows behind one common pipeline boundary, including Optuna-backed tuning paths that still select one final checkpoint per study. | [ADR-006](#adr-006), [ADR-017](#adr-017), [ADR-024](#adr-024), [ADR-025](#adr-025), [ADR-029](#adr-029), [ADR-030](#adr-030), [ADR-031](#adr-031) |
| Clustering, evaluation, and coverage | These stages are kept modular and configurable so that structure analysis can evolve without changing the rest of the pipeline. The analytical extension evaluation adds a reproducible posthoc before/after comparison without retraining representation models, plus final controls for ranked gap budgets and reconstructed-feature isolation. | [ADR-007](#adr-007), [ADR-008](#adr-008), [ADR-009](#adr-009), [ADR-018](#adr-018), [ADR-019](#adr-019), [ADR-032](#adr-032), [ADR-036](#adr-036) |
| Gap analysis and reconstruction boundaries | Gap detection and geometry reconstruction are central to the toolkit contribution, so their workflow options and safety boundaries are explicitly documented as architectural decisions. | [ADR-010](#adr-010), [ADR-011](#adr-011), [ADR-020](#adr-020), [ADR-021](#adr-021) |
| Visualization consistency | Plots are part of the research output, so plotting responsibilities and style conventions were standardized instead of being left scattered across modules. | [ADR-022](#adr-022), [ADR-026](#adr-026) |

## ADR Collection

The ADR collection is the authoritative source for the full decision rationale. It is maintained in:

- `docs/arc42/decision-records/README.md`
- `docs/arc42/decision-records/ADR-*.md`

The most important point is that the architecture was not shaped by one single design decision, but by a sequence of explicit decisions around modularity, reproducibility, and configurable workflows.

## The ADRs

_In the original, the ADRs are separate files beside this section, which deliberately does not repeat them. This site has no place for loose files next to a section, so they follow here unchanged, together with the convention from the collection's README._

### ADR convention {#adr-convention}

- Filename: `ADR-XXX-short-title.md` (consecutive numbering)
- Title: `ADR-XXX: Decision Title`
- Metadata: `Status`, `Date`, `Decision`
- Body: keep concise (2-3 short sentences)

Write ADRs only for high-level architecture/process decisions that affect structure, data flow, or reproducibility.
Do not create ADRs for small implementation edits or routine code tweaks.

### ADR-000: ADR Usage Guidelines {#adr-000}

- Status: Accepted
- Date: 2026-02-28
- Decision: Use ADRs only for high-level architecture and process decisions.

ADRs in this project document stable decisions that shape structure, data flow, or reproducibility. Minor implementation edits (for example: print format changes, moving a call inside one file, small refactors) are not documented as separate ADRs.

### ADR-001: Pandas As Central Data Object {#adr-001}

- Status: Accepted
- Date: 2026-02-27
- Decision: Use pandas DataFrames as the central pipeline object, with temporary NumPy conversion at ML/clustering boundaries.

The target dataset size is within practical pandas limits for this project context. This keeps debugging and metric computation straightforward while preserving compatibility with sklearn-style workflows.

### ADR-002: Geometry Ingestion Baseline {#adr-002}

- Status: Accepted
- Date: 2026-02-28
- Decision: Keep ingestion minimal and geometry-focused: load from config, filter `"patch"` columns, and support reproducible random sampling.

This defines the current ingestion scope without introducing extra abstraction layers. The behavior is controlled via YAML (`input_path`, `sample_size`, `sample_seed`) to keep runs reproducible and easy to adjust.

### ADR-003: Data Artifact Versioning Policy {#adr-003}

- Status: Accepted
- Date: 2026-02-27
- Decision: Do not version database extracts, derived sample datasets, or large runtime artifacts in Git; keep `data/`, `runs/`, and `artifacts/` local-only except for explicitly synthetic test fixtures.

Repository history should contain code, documentation, and synthetic test fixtures, not real or derived database content. This keeps pushes reliable, avoids publishing restricted data, and preserves repository hygiene for reproducible development.

The Roboforming database used in the thesis experiments is proprietary and is not versioned in this repository. Derived database subsets and experiment extracts are excluded from both the current public tree and the public Git history. For FAIRness and reproducibility, the repository publishes the software, configuration structure, architecture documentation, and synthetic loader fixtures; access to the restricted research database can only be requested from Jan Schäfer at `schaefer@lps.ruhr-uni-bochum.de` and remains subject to LPS/Ruhr University Bochum approval and applicable data-use conditions.

### ADR-004: Minimal Geometry Validation Baseline {#adr-004}

- Status: Accepted
- Date: 2026-02-28
- Decision: Apply a strict but simple validation baseline before representation steps.

Validation currently enforces non-empty input, numeric-only columns, no missing values, and no constant columns. This is intentionally minimal and provides immediate pass/fail feedback for early pipeline iterations.

### ADR-005: Standard Scaling Baseline {#adr-005}

- Status: Accepted
- Date: 2026-02-28
- Decision: Use `StandardScaler` as the initial representation preprocessing baseline.

The first scaling implementation mirrors the reference notebook approach while staying lightweight. The scaler function returns both scaled data and the fitted scaler object to support later transform and inverse-transform steps.

### ADR-006: PCA First Representation Baseline {#adr-006}

- Status: Accepted
- Date: 2026-02-28
- Decision: Start representation work with a simple PCA baseline before introducing VAE.

For early testing, PCA provides a fast and interpretable representation path with clear explained-variance metrics. The number of PCA output components is config-driven (`representation.pca_components`, currently set to `75` for inspection), while the explained-variance plot display range is separately config-driven (`representation.explained_variance_plot_components`, currently `3`) to keep the plot readable.

### ADR-007: Basic KMeans Baseline {#adr-007}

- Status: Accepted
- Date: 2026-02-28
- Decision: Use KMeans as the first clustering baseline, executed on PCA-reduced data with fixed `random_state` and `n_init`.

KMeans is selected for the first clustering iteration because it is simple, fast, and easy to interpret while pipeline foundations are still being validated. Clustering runs on PCA-reduced data to stabilize distance-based behavior and reduce dimensional complexity. The implementation remains intentionally minimal for now, with orchestration in `main.py` and core KMeans sweep logic in `clustering/kmeans_cluster.py`; deeper modularization is postponed to later iterations.

### ADR-008: Evaluation Module Boundary {#adr-008}

- Status: Accepted
- Date: 2026-03-01
- Decision: Introduce a minimal M4 evaluation step that only evaluates the finalized pipeline outputs and does not rerun representation or clustering.

M4 receives finalized artifacts (`X_original`, reduced representation used for clustering, labels, centroids, and metadata) and computes aggregate, structure, compactness, and separation metrics in one structured result object. Representation remains responsible for representation-specific metrics (for example explained variance), and clustering remains responsible for clustering-run metrics and artifacts (for example inertia, labels, centroids). This separation keeps module responsibilities clear, avoids duplicate computation, and preserves reproducibility.

### ADR-009: kNN Coverage Baseline And Separation Of Evaluation Concerns {#adr-009}

- Status: Accepted
- Date: 2026-03-01
- Decision: Introduce a minimal kNN-distance-based geometric coverage baseline in `evaluation/coverage.py` and keep it separate from clustering-quality metrics in `evaluation/metrics.py`.

Coverage now measures local sample density in embedding space via k-th nearest-neighbor distances and a simple inverse-distance coverage score, independent of clustering labels. `metrics.py` remains focused on clustering and structure quality, while `coverage.py` holds dataset-level geometric coverage logic and visualization. This keeps responsibilities explicit and supports later gap-analysis extensions without mixing concerns.

### ADR-010: Latent kNN Gap Detector Baseline {#adr-010}

- Status: Accepted
- Date: 2026-03-02
- Decision: Use a minimal latent-space gap detector based on random candidate sampling and nearest-neighbor distance scoring.

Candidates are sampled uniformly in the latent bounding box and scored by Euclidean distance to the nearest reference point. Top candidates are selected with a greedy max-min rule to reduce redundancy across sparse regions. The baseline is config-driven (`n_candidates`, `top_n`, `random_seed`) and includes a simple 2D visualization with gap points highlighted in red.

### ADR-011: Deterministic Inverse Geometry Suggestions {#adr-011}

- Status: Accepted
- Date: 2026-03-02
- Decision: Reconstruct gap candidates from latent space to raw 75-feature geometry deterministically via inverse PCA and inverse scaling.

The geometry suggestion baseline performs no clustering reuse, manifold filtering, or similarity pruning; it only maps selected latent gaps back to feature space and validates numeric stability. For baseline validation, the highest-ranked reconstructed candidate is visualized with a simple 3D patch-surface plot.

### ADR-012: Centralized Runtime Timing In Main Orchestration {#adr-012}

- Status: Accepted
- Date: 2026-03-03
- Decision: Measure runtime at orchestration level via a shared timing utility (`utils/timing.py`) and keep module implementations free of timing logic.

Major pipeline steps are wrapped in `timed_step(...)` in `main.py`, which prints step duration and returns the unchanged function result plus duration. This keeps timing concerns centralized, preserves module signatures and behavior, and maintains clean separation of concerns.

### ADR-013: Immutable Run Manager Artifacts {#adr-013}

- Status: Accepted
- Date: 2026-03-03
- Decision: Centralize run artifact management in `pipeline/run_manager.py` and keep all domain modules free of filesystem responsibilities.

Each execution now creates an immutable run folder (`runs/YYYYMMDD_HHMMSS/`) containing config snapshot, run metadata, metrics, full console log, and plots. `main.py` orchestrates persistence through RunManager, while module logic remains focused on computation only.

### ADR-014: Tabular Loader Generalization {#adr-014}

- Status: Accepted
- Date: 2026-03-13
- Decision: Generalize ingestion to tabular datasets where rows are samples and columns are feature variables, with config-driven feature selection and support for compatible multi-file loading.

The loader now supports `.csv`, `.parquet`, and `.feather` inputs, accepts one file or a list of files, and concatenates them only when the selected feature schema matches exactly. Feature selection is configured via simple modes (`all_numeric`, `contains`, `startswith`, `endswith`, `exact`) so the toolkit is no longer tied to the dataset-specific `"patch"` naming convention.

### ADR-015: Config-Driven Structural Validation {#adr-015}

- Status: Accepted
- Date: 2026-03-13
- Decision: Keep ingestion validation as a small, side-effect-free structural check that enforces required dataset conditions before representation and clustering, with selected thresholds driven by config.

The validator checks for non-empty data, minimum sample count, optional exact feature count, numeric-only columns, absence of missing values, and absence of constant columns. It raises clear errors on failure and otherwise returns passed checks to `main.py`, where user-visible reporting is printed and captured by the run manager.

### ADR-016: Configurable Scaling Strategy {#adr-016}

- Status: Accepted
- Date: 2026-03-13
- Decision: Make representation scaling configurable via `representation.scaling_strategy`, supporting `standard`, `minmax`, and `none`, while keeping one consistent scaler interface for downstream steps.

Standard scaling remains the default baseline, but alternative strategies can now be selected without changing pipeline code. The scaler module always returns transformed data plus an object with `inverse_transform`, including an identity scaler for `none`, so later modules do not need scaling-specific branches.

### ADR-017: Config-Driven Embedding Module {#adr-017}

- Status: Accepted
- Date: 2026-03-15
- Decision: Use one `representation.embedding` module as the single boundary for dataset embedding, selected via `representation.method`, while keeping a stable downstream contract of `(embedding_df, embedding_metrics, embedding_model)`.

PCA remains available as a simple deterministic baseline, and VAE is added through the same interface with config-driven training or checkpoint loading, method-specific metrics, and method-specific plots. The embedding model must always expose `inverse_transform`, so clustering, evaluation, gap detection, and geometry reconstruction stay method-agnostic; trained VAE checkpoints are stored under `artifacts/models/vae` and never overwrite an existing file.

### ADR-018: Config-Driven Clustering Module {#adr-018}

- Status: Accepted
- Date: 2026-03-15
- Decision: Use one `clustering.clustering` module as the single boundary for clustering, selected via `clustering.method`, with support for `kmeans`, `hdbscan`, and `combo`.

All clustering methods operate on the embedding output rather than PCA-specific inputs and return one stable downstream result structure with full sample-level labels plus method-specific metadata. `kmeans` keeps its k-selection sweep and plots, `hdbscan` keeps density-based clustering with explicit noise handling, and `combo` runs HDBSCAN first and then re-clusters only the HDBSCAN noise subset with KMeans before merging all labels into one final clustering; in combo mode, both stages use the HDBSCAN embedding space to keep the method internally consistent.

### ADR-019: Generic Evaluation Metrics {#adr-019}

- Status: Accepted
- Date: 2026-03-16
- Decision: Keep evaluation centered on generic finalized-clustering metrics, and expose representation-specific and clustering-specific summaries as compact method-dependent blocks instead of mixing them into one centroid-based metric set.

The evaluation module now reports only generic quality and cluster-structure metrics in its core output and no longer computes centroid-based compactness or separation summaries. Representation-specific details (for example PCA explained variance or VAE reconstruction summaries) and clustering-specific details (for example KMeans best inertia or HDBSCAN persistence and DBCV) remain available as small method-dependent summaries, while the kNN coverage scalar was renamed from `coverage_score` to `inverse_mean_knn_distance` to make its meaning explicit.

### ADR-020: Configurable Gap Analysis Workflows {#adr-020}

- Status: Accepted
- Date: 2026-03-16
- Decision: Generalize gap analysis from a fixed latent-space baseline into a configurable embedding/geometry workflow with selectable sampling, reference targets, distance metrics, and an optional two-step selection path with iterative step-1 saturation.

Gap detection now uses method-agnostic `embedding` terminology and extends the [ADR-010](#adr-010) baseline with configurable sampling (`"bounding_box"` or `"gaussian"`), configurable reference targets (all embedding points, embedding medoids, embedding centroids, all real-geometry points, and real-geometry medoids), configurable distance metrics (Euclidean, cosine, Pearson), and an optional nested `two_step` workflow aligned with the reference notebook. Single-step candidate selection remains greedy so selected gaps act as added references, while two-step now resamples iteratively and saturates the step-1 reference set after each selected candidate. Candidate records expose both the nearest original reference and the nearest effective reference, and plot saving is limited to figures created in the current plot context so run artifacts stay correctly named.

### ADR-021: Geometry Suggestion Boundaries {#adr-021}

- Status: Accepted
- Date: 2026-03-19
- Decision: Keep geometry suggestion reconstruction generic and feature-count-dynamic, with reconstructed-geometry plotting selected explicitly by config.

Geometry suggestions validate reconstructed feature count against the original raw input dimensionality instead of a hardcoded `75`, and reconstructed outputs are stored under the generic key `reconstructed_features`. The reconstruction and std-range validation path remains embedding-method-agnostic and config-driven, while plotting is selected through `gap_analysis.reconstructed_plot` so patch-surface, zmap-heatmap, and zmap-surface visualizations can coexist without changing reconstruction logic.

### ADR-022: Centralized Visualization Module {#adr-022}

- Status: Accepted
- Date: 2026-03-19
- Decision: Centralize pipeline plotting in `utils.visualization` and keep computation modules focused on producing data and metrics.

Plotting functions for representation, clustering, coverage, gap candidates, and reconstructed geometries now live in one visualization module instead of being spread across the domain modules. This keeps the public plotting surface in one place, simplifies `main.py` imports, and makes later plot cleanup more manageable while preserving the current plot outputs exactly.

### ADR-023: Pipeline Orchestration Boundary {#adr-023}

- Status: Accepted
- Date: 2026-03-19
- Decision: Centralize end-to-end pipeline orchestration in a dedicated `pipeline` package and keep `main.py` as a thin CLI wrapper.

The runner now owns `RunManager`, timing, plot contexts, and artifact persistence, while reporting is split into a dedicated reporting layer and compute modules remain computation-focused. This preserves the current logs, saved artifacts, and runtime behavior while making the orchestration boundary easier to maintain and test.

### ADR-024: Notebook-Aligned VAE Standard {#adr-024}

- Status: Accepted
- Date: 2026-03-20
- Decision: Standardize RGCAT on one notebook-aligned VAE implementation and drop compatibility with earlier experimental VAE checkpoints.

The VAE path now uses the notebook-style `VAE_01` backbone and loss formulation as the only supported implementation, while legacy architecture branches and old stored checkpoints are removed. This keeps the representation module simpler, makes the default behavior easier to reason about, and aligns VAE-based clustering and gap analysis with the reference workflow more directly.

### ADR-025: VAE Optuna Tuning Mode {#adr-025}

- Status: Accepted
- Date: 2026-03-20
- Decision: Add a dedicated `representation.vae.mode: "tune"` workflow that uses Optuna only for VAE hyperparameter search, saves the best parameters and final checkpoint, and keeps clustering and gap-analysis settings fixed during tuning runs.

VAE tuning is now treated as a first-class representation workflow rather than an external script or an always-on feature in normal analysis runs. This keeps `load`, `train`, and `tune` behavior explicit in config, preserves a clean default pipeline path, and limits Optuna scope to the part of the pipeline where hyperparameter search is currently most meaningful. Current limitation: tuning optimizes only VAE loss, not downstream clustering or gap quality.

### ADR-026: Standardized Plot Style {#adr-026}

- Status: Accepted
- Date: 2026-03-21
- Decision: Centralize plot typography, subtitle handling, figure finalization, and export DPI in the visualization layer, and keep plotting triggered only from the pipeline runner.

Plots are now treated as reproducible pipeline artifacts rather than ad-hoc visual side effects. This keeps wording, sizing, layout, and saved-image quality consistent across PCA, VAE, clustering, coverage, and gap-analysis outputs, and makes method-comparison figures easier to compare and trust.

### ADR-027: Unified Repository and Project Root {#adr-027}

- Status: Accepted
- Date: 2026-03-26
- Decision: Remove the extra `rgcat/` wrapper and make the Git repository root the project root with a hard cutover and no compatibility layer.

This simplifies setup, documentation, licensing, and future publication by using one standard root for code, configs, docs, and metadata. Historical generated run artifacts are preserved unchanged, even if they still contain old absolute paths or earlier `rgcat/` path references.

### ADR-028: VaDE Through One Top-Level Joint Method {#adr-028}

- Date: `2026-03-28`
- Status: accepted
- Decision: Add VaDE as a first-class coupled deep-clustering workflow behind one top-level `joint_method` switch instead of requiring separate method selection in both `representation` and `clustering`.

VaDE combines representation learning and clustering more tightly than the existing staged methods, but the surrounding pipeline still benefits from stable stage boundaries. The chosen integration therefore activates VaDE through one global switch, while keeping the downstream contract unchanged: the representation step still returns an embedding, metrics, and an inverse-transform-capable model object, and the clustering step still returns one standardized clustering result structure. This keeps configuration clearer, avoids duplicated method selection, and lets evaluation, coverage, gap detection, geometry suggestion, plotting, and run-artifact generation continue to work through the same orchestration model.

### ADR-029: Single-Objective Optuna with SQLite Dashboard Persistence {#adr-029}

- Date: 2026-03-28
- Status: accepted

#### Context

The existing VAE tuning mode already uses Optuna, but the original version tuned only a small set of hyperparameters and used one in-memory study. The next iteration needs broader architecture and training tuning, while still fitting the existing pipeline shape and remaining easy to inspect locally.

#### Decision

- Decision: Keep VAE Optuna as a single-objective workflow while expanding the search space to architecture and training parameters, persist studies in one SQLite file, and support inspection through `optuna-dashboard`.
- The optimized objective remains one scalar chosen from the configured VAE validation losses.
- Additional trial metrics are still recorded as trial metadata, but they are not treated as joint optimization targets.
- SQLite is used as the default persistent Optuna backend because it is file-based, simple to manage locally, and directly compatible with the dashboard.

#### Consequences

- Tune runs still produce one best trial and one final retrained checkpoint, which keeps downstream pipeline execution deterministic and simple.
- The tuning workflow now supports broader model-specific search, including hidden-layer configuration, activation, optimizer, dropout, and weight decay.
- Users can inspect completed studies through `optuna-dashboard` without needing a separate database server.
- Current limitation: cluster-aware trial objectives and broader heterogeneity/homogeneity-style measures are intentionally deferred, because they would require downstream clustering inside every trial and would turn representation tuning into full pipeline tuning.

### ADR-030: VaDE Optuna with Fixed Cluster Count per Study {#adr-030}

- Date: 2026-03-29
- Status: accepted

#### Context

The coupled VaDE path already supports `train` and `load` workflows behind the top-level `joint_method: "vade"` switch. The next step is to add Optuna-based tuning without introducing a second tuning framework or breaking the stable downstream pipeline contract shared by representation, clustering, evaluation, coverage, and gap analysis.

VaDE differs from the staged VAE path because the model couples representation learning with a Gaussian-mixture clustering structure. This raises two design questions:

- whether one study should tune more than one objective at once
- whether one study should also vary the configured number of clusters

#### Decision

- Decision: Add `representation.vade.mode: "tune"` as a single-objective Optuna workflow that reuses the existing SQLite-backed persistence and dashboard pattern.
- The optimized objective in v1 is `val_reconstruction_error_mean`.
- Additional per-trial metrics are recorded for inspection, but they are not treated as joint optimization targets.
- Each VaDE study is tied to one fixed `clustering.vade.n_clusters` value. If the configured cluster count changes, the model must be retuned in a separate study.
- SQLite remains the persistent backend because it is file-based, easy to manage locally, and directly compatible with `optuna-dashboard`.

#### Consequences

- VaDE tune runs produce one best trial, retrain one final VaDE checkpoint on the full dataset, and then continue the normal pipeline with that checkpoint.
- The VaDE tuning workflow can search model and training parameters such as latent dimensionality, hidden-layer widths, activation, dropout, pretraining and clustering learning rates, and the VaDE-specific loss weights.
- Downstream clustering quality, coverage, and gap-detection metrics remain outside the VaDE tuning objective in this iteration.
- A tuned parameter set should not be assumed to transfer cleanly across different configured cluster counts, because the fitted mixture structure changes with `n_clusters`.

### ADR-031: Optuna TPE Sampling Without Pruning {#adr-031}

- Date: 2026-04-13
- Status: accepted

#### Context

The VAE and VaDE tuning paths use Optuna with mixed search spaces: categorical, integer, and continuous parameters. Trials are expensive, so random search would waste too many runs. At the same time, the current code scores a trial only after full training, so there is no clear early signal for stopping weak trials safely.

#### Decision

- Use Optuna's `TPESampler` for both VAE and VaDE tuning.
- Do not enable Optuna pruning now.
- Revisit pruning only if larger or full-data tune runs become too slow to handle.

#### Consequences

- TPE gives smarter search than random sampling and fits the current mixed search spaces well.
- Every trial currently runs to completion because no pruner is configured and the training loops do not report intermediate values through `trial.report(...)` and `trial.should_prune()`.
- Pruning would only make sense later if runtime pressure becomes real and early validation curves prove reliable enough to stop weak trials safely.

### ADR-032: Analytical Extension Evaluation {#adr-032}

- Status: Accepted
- Date: 2026-05-04
- Decision: Add a configurable posthoc extension-evaluation step after gap detection and geometry suggestion, comparing the original embedding against the original embedding plus selected gap candidates without retraining representation models.

#### Context

Method comparison needs a reproducible before/after statement about geometric coverage improvement. Repeating representation training or Optuna tuning for every analytically extended candidate set would be expensive and would mix method comparison with another training process.

#### Decision

- Evaluate `Z_alt` against `Z_alt + Z_gap` after the normal gap-analysis workflow.
- Use uniform probe points inside the original embedding bounding box for the primary coverage-improvement comparison.
- Report aggregate relative reductions as `1 - after_stat / before_stat` and report pointwise absolute distance decreases separately.
- Report the fraction of probe points improved by the selected candidates.
- Report candidate novelty as nearest-neighbor distance from each gap candidate to the original embedding.
- Report candidate diversity as nearest-neighbor distance between selected gap candidates.
- Reuse `global.random_seed` and `coverage.embedding_components_mode` instead of adding extension-specific seed or dimensionality settings.
- Rerun only the configured clustering method on the original and analytically augmented embedding for `kmeans`, `hdbscan`, and `combo`.
- Always skip VaDE cluster before/after comparison because a valid coupled VaDE comparison would require retraining the model.

#### Consequences

- The output directly supports comparison of pipeline variants through a final `Evaluation Summary` block and a top-level `extension_evaluation` object in `metrics.json`.
- The step remains deterministic, local, and much cheaper than retraining representation models.
- The result is an analytical assessment of proposed candidates, not a physical database extension and not a geometric or manufacturing-validity check.

### ADR-033: Flat Vector Feature Expansion {#adr-033}

- Status: Accepted
- Date: 2026-05-11
- Decision: Add a generic `feature_expansion.mode: "flat_vector"` option that expands one selected packed vector column into numeric feature columns during ingestion.

Some datasets store one local geometry representation as a single flat vector column. Expanding this representation inside ingestion keeps downstream validation, scaling, representation learning, clustering, coverage analysis, and gap detection unchanged because they still receive a regular numeric feature matrix.

Feature selection and feature expansion are intentionally separated. `data.feature_selection` decides which source column is selected. `data.feature_expansion` then defines whether that selected column is left unchanged or expanded as a flat vector. The expansion settings validate vector size, define the delimiter for string-backed vectors, and define the generated output column prefix.

### ADR-034: Additional Context Feature Columns {#adr-034}

- Status: Accepted
- Date: 2026-05-14
- Decision: Add `data.additional_feature_columns` so numeric context columns can be appended after feature selection and optional flat-vector expansion.

Some datasets combine a dense geometry vector with separate numeric context values. Appending these columns after expansion keeps downstream scaling, embedding, clustering, coverage, gap detection, reconstruction, and extension evaluation unchanged because all stages still receive one numeric feature matrix.

Reconstructed zmap plots select grid values by prefix and display configured context features as annotations. Constant context columns remain rejected by validation because they do not add information to the analysis.

### ADR-035: Static HTML Run Report {#adr-035}

- Status: Accepted
- Date: 2026-05-14
- Decision: Write a dependency-free `report.html` into each successful run folder by default.

The report is a local inspection artifact for method comparison runs. It summarizes the existing run metadata, metrics, evaluation summary, plots, and artifact links without computing new results or replacing the machine-readable files.

A static HTML file was chosen instead of a web app or live dashboard so the feature needs no server, no frontend framework, no CDN, and no additional runtime dependency. `metrics.json`, `config.yaml`, `run_info.yaml`, and `logs.txt` remain the technical sources of truth.

### ADR-036: Final Evaluation Controls {#adr-036}

- Status: Accepted
- Date: 2026-05-16
- Decision: Add final evaluation controls for method comparison: random output-budget baselines, final gap-assignment entropy, ranked gap-budget saturation, and geometry-space isolation reduction on underrepresented reconstructed-feature tails.

#### Context

Embedding-space coverage improvement is useful for checking whether a pipeline fills sparse regions in its own representation space. It is not enough by itself for comparing PCA, VAE, and VaDE, because their embedding spaces can have different scales and geometries. A shared post-reconstruction control metric is needed, but uniform probing in the high-dimensional original feature box would mostly sample unrealistic space.

#### Decision

- Keep embedding probe coverage as the pipeline-internal analytical before/after metric.
- Add `gap_analysis.selection_strategy: "random"` as a naive baseline that directly samples `top_n` final candidates without ranked gap logic.
- Treat random as an output-budget baseline, not as a compute-budget-matched algorithm comparison.
- Add final gap-assignment entropy as a selected-gap diversity diagnostic over nearest reference labels or indices.
- Add gap-budget saturation over prefixes of the ranked gap list. Random is skipped for this analysis because it has no meaningful ranked prefix curve.
- Add geometry-space isolation reduction after reconstruction.
- Compute geometry-space isolation reduction in the standardized original feature space.
- Define the evaluation set as the underrepresented tail of real `X_alt` points by nearest-neighbor distance inside `X_alt`.
- Use the full `X_alt` as the reference pool, and use `global.random_seed` only for subsampling within the tail.
- Require identical feature names and feature order between `X_alt` and reconstructed `X_gap`.
- Record schema hash, `X_alt` shape, tail definition, eval count, and seed so cross-run comparisons can be checked.

#### Consequences

- The shared geometry-space metric measures reduction of isolation among underrepresented real geometries, not uniform 101D empty-space coverage.
- Final gap-assignment entropy supports diversity and budget interpretation, but coverage improvement remains the primary effectiveness metric.
- Cross-representation comparison remains conditional on identical input feature schema, dataset basis, tail definition, and seed.
- Two-step gap analysis is evaluated as a complete strategy; possible advantages from higher internal search effort are reported as a method limitation rather than isolated away.
- The added metrics remain analytical controls and do not validate physical or manufacturing feasibility of reconstructed candidates.
