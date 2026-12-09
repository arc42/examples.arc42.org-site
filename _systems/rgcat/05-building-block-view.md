---
title: Building Block View
order: 5
---

This section describes the static internal structure of `rgcat`. The view follows the package structure under `src/` and focuses on the main architectural building blocks rather than individual functions or classes.

The CLI entry point in `src/main.py` only forwards execution to the pipeline runner and is therefore not modeled as a separate building block here. Dynamic execution order is described later in section 6.

## 5.1 Whitebox Overall System

The overall system is split into one orchestration block, five analysis-stage blocks, and one shared support block. The diagram below shows the dominant dependencies between these building blocks.

![Level 1: the pipeline package orchestrates the analysis stages ingestion, representation, clustering, evaluation and gap_analysis, all of which use the shared utils package](../images/05-level1-whitebox.png)

This decomposition was chosen to keep responsibilities cohesive: `pipeline` coordinates the run, the stage packages contain the actual analysis logic, and `utils` holds shared support code.

The building blocks of the overall system are summarized below.

| Building block | Responsibility | Main interfaces / outputs | Code location |
| --- | --- | --- | --- |
| `pipeline` | Orchestrates the full run, resolves settings, connects the stages, and saves reproducible artifacts. It also activates the coupled VaDE path through `joint_method` without changing the downstream stage contract. | `run_pipeline(...)`, typed run state, logs, metrics, plot and run-artifact handling | `src/pipeline/` |
| `ingestion` | Loads configured datasets, selects feature columns, expands flat vector columns, and appends optional numeric context features. | selected geometry table, validation checks | `src/ingestion/` |
| `representation` | Scales the input data and builds the configured lower-dimensional representation. | scaled data, embedding data, fitted scaler, fitted representation model, representation metrics | `src/representation/` |
| `clustering` | Runs the configured clustering workflow on the embedding. | cluster labels, centroids or medoids, clustering metrics | `src/clustering/` |
| `evaluation` | Computes quality, coverage, and analytical extension metrics for the current representation, clustering result, and selected gap candidates. | evaluation object, kNN coverage statistics, extension before/after comparison, gap-budget saturation, geometry-space isolation reduction | `src/evaluation/` |
| `gap_analysis` | Detects sparse candidate regions and reconstructs geometry suggestions from selected gaps. | scored gap candidates, reconstructed geometry suggestions | `src/gap_analysis/` |
| `utils` | Provides shared support code used across several blocks, including configurable reconstructed-geometry plotting for grid features and context annotations. | configuration parsing, plotting helpers, timing helpers, array helpers | `src/utils/` |

## 5.2 Level 2: Whitebox of `pipeline`

`pipeline` is refined further because it is the architectural control point of the toolkit. It does not contain the scientific methods themselves, but it coordinates all stage packages and owns the main reproducibility-related responsibilities.

In practice, `runner.py` loads the raw YAML configuration, converts it into `PipelineSettings`, creates a `PipelineRunResult`, and then fills that result object step by step as the run progresses. `reporting.py` and artifact handling read from this shared run state instead of rebuilding their own local view of the pipeline.

![Level 2 of pipeline: runner.py uses reporting.py, html_report.py, run_manager.py and models.py, plus the analysis stage packages and utils](../images/05-level2-pipeline.png)

For clarity, the external dependencies of `runner.py` are grouped into `analysis stage packages` and `utils`. Their internal structure is already shown in the level-1 view.

The internal building blocks of `pipeline` are summarized below.

| Building block | Responsibility | Main interfaces / outputs | Code location |
| --- | --- | --- | --- |
| `runner.py` | Central orchestration of the end-to-end run. Loads config, builds settings, calls all stages, triggers plots, and assembles the final result. | `run_pipeline(...)`, stage coordination, final metrics payload | `src/pipeline/runner.py` |
| `models.py` | Defines typed data structures shared across the pipeline. | `PipelineSettings`, `PipelineRunResult` | `src/pipeline/models.py` |
| `run_manager.py` | Creates immutable run folders and persists config, logs, plots, metrics, and run metadata. | `RunManager`, artifact paths, console capture, plot saving | `src/pipeline/run_manager.py` |
| `reporting.py` | Formats the human-readable console summaries of a run. | run header, setup summary, coverage summary, gap summary, final `Evaluation Summary`, final footer | `src/pipeline/reporting.py` |
| `html_report.py` | Builds the dependency-free static dashboard for a completed run from the current run state, metrics, metadata, and saved plots. | `report.html`, relative artifact links, plot gallery | `src/pipeline/html_report.py` |
