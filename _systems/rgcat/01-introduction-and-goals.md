---
title: Introduction and Goals
order: 1
---

This section introduces the architectural purpose of `rgcat` and the main goals that shaped it.

Earlier research work established the Roboforming approach, the geometry storage model based on `25` patches with `3` parameters each, and the value of extending the database with gap-based geometries, including the result that such extension improves neural-network predictions of the deviation between target and actually formed geometries. RGCAT provides the software toolkit needed to support that extension process in a structured and reproducible way.

The long-term goal is to help future work extend the database with real manufactured geometries and measured process data so that later prediction models can reduce production error and support industrial use of Roboforming.

## 1.1 Requirements Overview

The core objective of `rgcat` is to provide an end-to-end, configurable software library for analyzing a Roboforming geometry database and deriving gap-based geometry suggestions for future database extension.

This section summarizes the most important functional requirements and driving forces. Pipeline details are documented in [pipeline-walkthrough.md](https://github.com/Per-Starke/RGCAT-Roboforming-Geometric-Coverage-Analysis-Toolkit/blob/c4b7b2293c45d38e7bae2d7382809b3437c1b8d9/docs/usage/pipeline-walkthrough.md).

| Id | Requirement | Explanation |
| --- | --- | --- |
| F1 | Load and validate geometry datasets | The toolkit shall ingest tabular geometry data, support common file formats, and fail early on structural mismatches. |
| F2 | Build configurable representations | The toolkit shall provide deterministic and learned geometry representations, including PCA, VAE, and the coupled VaDE path. |
| F3 | Structure the database | The toolkit shall support clustering and related evaluation of the represented geometry space. |
| F4 | Quantify coverage and heterogeneity | The toolkit shall provide metrics that make underrepresented regions of the database visible and comparable. |
| F5 | Identify gap candidates | The toolkit shall sample and score candidate geometries in a configurable workflow to identify promising database extensions. |
| F6 | Reconstruct geometry suggestions | The toolkit shall transform selected candidate points back into geometry parameter form so they can be inspected and later manufactured. |
| F7 | Support reproducible experimentation | The toolkit shall save configs, metrics, logs, and plots so that runs can be repeated, compared, and reused in later research work. |

## 1.2 Quality Goals

The following quality goals are the most important architecture-relevant criteria for judging `rgcat`.

| Priority | Quality goal | Concrete meaning for `rgcat` |
| --- | --- | --- |
| 1 | Reproducibility | The same dataset, configuration, and seed shall lead to repeatable runs with preserved logs, metrics, plots, and config snapshots. |
| 2 | Modularity | Representation, clustering, evaluation, and gap-analysis stages shall remain structurally separated so methods can be replaced without redesigning the whole pipeline. |
| 3 | Configurability | Common experiment variations shall be expressible through YAML configuration instead of code edits. |
| 4 | Comparability across runs | Results from different embeddings, clustering methods, and gap-analysis settings shall be directly inspectable through a consistent artifact structure. |
| 5 | Extensibility within project scope | The toolkit shall provide clear boundaries for adding further methods later without turning the current implementation into an over-engineered framework. |

## 1.3 Stakeholders

The following stakeholders are the most relevant for the architecture and its documentation.

| Role | Contact / context | Expectations |
| --- | --- | --- |
| Researcher / developer | RGCAT user | Needs a reliable and understandable toolkit for experiments, method comparison, and interpretation. |
| Supervisors / reviewers | Roboforming research context | Expect a methodologically sound, extensible, and well-documented software basis for future database extension work. |
| Technical reviewers | Architecture and implementation review | Need a clear architectural explanation showing that the system is purposeful, modular, and technically justified. |
| Future Roboforming project context | Later research work, follow-up project work, and the long-term path toward industrial use | Needs reproducible runs, understandable module boundaries, reusable artifacts, practical installation on different research machines, and support for systematic database growth so later prediction models can improve process quality and reduce production error. |
