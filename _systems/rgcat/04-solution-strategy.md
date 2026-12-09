---
title: Solution Strategy
order: 4
---

This section summarizes the few central decisions that shape `rgcat`.

The system is designed as a practical research toolkit for repeatable Roboforming database analysis, not as a web service or production platform. The solution strategy therefore focuses on a small number of architectural ideas that support method comparison and later follow-up use.

## Python-Based Scientific Software Stack

`rgcat` is implemented in Python. This was chosen because the analysis workflow requires a combination of tabular data handling, machine-learning workflows, visualization, and fast iteration on research machines. The implementation uses a focused scientific stack: `pandas` for tabular data handling, `scikit-learn` for preprocessing and classical machine-learning components, `PyTorch` for learned latent representations, `ClustPy` for the coupled VaDE path, `hdbscan` for density-based clustering, `matplotlib` for plots, and YAML-based configuration for experiment control.

## Configuration-Driven Pipeline

The main workflow is controlled through YAML configuration instead of code edits. This makes it possible to vary datasets, scaling strategies, representations, clustering methods, gap-analysis settings, and analytical extension-evaluation settings while keeping the implementation stable. It also supports cleaner method comparison.

## Modular Stage Abstractions

The pipeline is split into stable stages for ingestion, representation, clustering, evaluation, and gap analysis. This allows methods within these stages to be exchanged without redesigning the full system. In particular, scaling, representation, clustering, gap-analysis workflows, and analytical extension evaluation are treated as configurable analysis stages rather than hardcoded one-off implementations.

For ordinary staged runs, representation and clustering remain separately selectable. For the coupled VaDE path, one top-level `joint_method` switch activates joint deep clustering while preserving the same downstream stage boundaries and run-artifact structure.

## Analytical Extension Evaluation

After gap detection and geometry suggestion, the pipeline can analytically compare the original embedding with the original embedding plus selected gap candidates. This supports method comparison without retraining representation models or repeating Optuna tuning. The comparison reports probe-based coverage improvement, candidate novelty and diversity diagnostics, final gap-assignment entropy, gap-budget saturation with prefix assignment-entropy diagnostics, optional cluster before/after deltas for staged clustering methods, and reconstruction counts. VaDE cluster comparison is skipped because a valid coupled comparison would require retraining the VaDE model.

## Reproducible Run Artifacts

Each run writes a complete artifact set, including the used configuration, logs, metrics, plots, and run metadata. This was chosen so that analysis results can be repeated, inspected later, and compared across configurations without relying on manual note-taking or notebook state. When analytical extension evaluation is enabled, the final `Evaluation Summary` is captured in `logs.txt` and the machine-readable result is stored under `extension_evaluation` in `metrics.json`.

## Local Research Tool Scope

`rgcat` is intentionally implemented as a local analysis toolkit. This keeps the system focused on the actual analysis problem and avoids unnecessary complexity from service deployment, remote APIs, or platform-style infrastructure. The result is a tool that stays easier to understand, easier to adapt during research work, and easier to reuse on different research machines.
