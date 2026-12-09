---
title: Context and Scope
order: 3
---

This section defines the boundary of `rgcat` and its most important communication partners.

`rgcat` is a local, configuration-driven analysis toolkit for Roboforming geometry databases. It is responsible for loading geometry data, building representations, clustering and evaluating the database structure, identifying gap candidates, reconstructing geometry suggestions, and saving reproducible run artifacts.

It is not responsible for:

- collecting real production data on the machine itself
- physically manufacturing suggested geometries
- measuring newly formed geometries
- training the later downstream neural networks that use the extended database

## 3.1 Business Context

The following diagram shows the business context of `rgcat`.

![Business context: the researcher, local filesystem, geometry datasets, configuration files and optional model checkpoints around RGCAT, which hands candidate geometries to the database extension workflow](../images/03-business-context.png)

The business communication partners are summarized below.

| Neighbor | Inputs to `rgcat` | Outputs from `rgcat` |
| --- | --- | --- |
| Researcher | run initiation, dataset choice, configuration choice, interpretation needs | plots, metrics, logs, run summaries, reconstructed gap suggestions |
| Local filesystem | datasets, configuration files, and optional model checkpoints | run artifacts, plots, model checkpoints, and Optuna study artifacts |
| Geometry datasets | raw tabular geometry data | no direct write-back during the run |
| Configuration files | analysis settings and method choices | copied config snapshot in run artifacts |
| Optional model checkpoints | saved VAE or VaDE checkpoint state for `load` mode | updated or newly saved VAE or VaDE checkpoint in `train` or `tune` mode |
| Database extension workflow | no direct runtime input, but provides the future application context for the suggestions | gap-based candidate geometries that can guide future database extension |

## 3.2 Technical Context

The following diagram shows the main technical interfaces of `rgcat`.

![Technical context: the researcher calls RGCAT from a terminal or IDE; RGCAT reads and writes the local filesystem, runs in a Python or Conda environment and computes tensors on CPU, CUDA or MPS](../images/03-technical-context.png)

The technical interfaces are summarized below.

| Neighbor | Technical interface | Used for |
| --- | --- | --- |
| Researcher | terminal or IDE on the local machine | starting runs, choosing configs, inspecting outputs |
| Local filesystem | file-based I/O | reading datasets, configs, and checkpoints; writing run artifacts and plots |
| Python / Conda environment | local Python runtime and installed packages | executing the full pipeline and all analysis stages |
| CPU / CUDA / MPS | PyTorch device interface | VAE and VaDE training, loading, tuning, encoding, and decoding |

For the current project scope, the technical context is intentionally simple: `rgcat` runs as a local analysis tool and does not depend on a web service or mandatory remote API during normal operation.
