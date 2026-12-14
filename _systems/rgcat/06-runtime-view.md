---
title: Runtime View
order: 6
---

This section documents two runtime scenarios that matter most for understanding `rgcat`. The first scenario covers system start and configuration handoff at the command-line boundary. The second covers a configured analysis run, first as a compact architectural overview and then as the retained detailed end-to-end view. A nested branch view finally explains the representation-specific control flow inside the analysis run.

## 6.1 Runtime Scenario 1: System Start and Configuration Handoff

The system-start scenario is intentionally small. It shows how the researcher starts the local application, how `main.py` resolves the command-line parameter, and where control passes into the analysis pipeline.

```mermaid
%%{init: {"theme":"base","sequence":{"messageAlign":"left"},"themeVariables":{"background":"#ffffff","primaryColor":"#e5e7eb","primaryTextColor":"#111827","primaryBorderColor":"#4b5563","lineColor":"#4b5563","secondaryColor":"#f3f4f6","tertiaryColor":"#f7f7f7","actorBkg":"#e5e7eb","actorBorder":"#4b5563","actorTextColor":"#111827","actorLineColor":"#6b7280","signalColor":"#4b5563","signalTextColor":"#111827","labelBoxBkgColor":"#f3f4f6","labelBoxBorderColor":"#6b7280","labelTextColor":"#111827","noteBkgColor":"#f7f7f7","noteBorderColor":"#6b7280","noteTextColor":"#111827","fontFamily":"Arial, sans-serif"}}}%%
sequenceDiagram
    actor Researcher
    participant Main as main.py
    participant Runner as pipeline.runner

    Researcher->>Main: start RGCAT with optional --config path
    Main->>Main: parse arguments and select supplied or default config
    Main->>Runner: run_pipeline(config_path)
    Note over Runner: Continue with runtime scenario 2
```
{: alt="Sequence: the researcher starts RGCAT, main.py selects the configuration and calls run_pipeline on the pipeline runner"}

**Arrow meaning:** Solid arrows denote synchronous calls or delegated work. Their returns are implicit.

If `--config` is omitted, `main.py` uses `configs/default.yaml`. If a standard exception propagates from the pipeline, the CLI wrapper converts it into exit status `1`; otherwise `main.py` completes normally. The structured `PipelineRunResult` returned by `run_pipeline()` is available to programmatic callers but is not exposed by the CLI wrapper.

## 6.2 Runtime Scenario 2: Configured Analysis Run

The configured analysis run is shown at two levels of detail. The overview communicates the architectural sequence with grouped responsibilities. The detailed view retains the more granular package-level scenario for technical traceability.

### 6.2.1 Architectural Overview

The overview combines operations that belong to the same receiver and omits individual return messages. This keeps the main processing sequence visible without hiding any analysis stage.

```mermaid
%%{init: {"theme":"base","sequence":{"messageAlign":"left"},"themeVariables":{"background":"#ffffff","primaryColor":"#e5e7eb","primaryTextColor":"#111827","primaryBorderColor":"#4b5563","lineColor":"#4b5563","secondaryColor":"#f3f4f6","tertiaryColor":"#f7f7f7","actorBkg":"#e5e7eb","actorBorder":"#4b5563","actorTextColor":"#111827","actorLineColor":"#6b7280","signalColor":"#4b5563","signalTextColor":"#111827","labelBoxBkgColor":"#f3f4f6","labelBoxBorderColor":"#6b7280","labelTextColor":"#111827","noteBkgColor":"#f7f7f7","noteBorderColor":"#6b7280","noteTextColor":"#111827","fontFamily":"Arial, sans-serif"}}}%%
sequenceDiagram
    participant Runner as runner.py
    participant RunManager as RunManager
    participant Ingestion as ingestion
    participant Representation as representation
    participant Clustering as clustering
    participant Evaluation as evaluation
    participant GapAnalysis as gap_analysis
    participant Output as reporting and html_report

    Runner->>RunManager: initialize run directory and capture console
    Runner->>Runner: load config, build settings, seed, and create run state
    Runner->>RunManager: save config snapshot
    Runner->>Ingestion: load and validate data
    Runner->>Representation: scale data and build embedding
    Runner->>Clustering: run configured clustering
    Runner->>Evaluation: compute metrics and kNN coverage
    Runner->>GapAnalysis: detect gaps and reconstruct suggestions
    Runner->>Evaluation: evaluate analytical extension
    Runner->>Output: emit summaries and optional HTML report
    Runner->>RunManager: save final metrics and run information
```
{: alt="Sequence overview of a configured run: runner.py calls RunManager, ingestion, representation, clustering, evaluation, gap analysis and reporting in turn"}

**Arrow meaning:** Solid arrows denote synchronous calls or delegated work. Return values are implicit and are stored by `runner.py` in the shared `PipelineRunResult`.

`RunManager` captures the console log and saves generated plots incrementally during the run. The last call therefore persists only the final metrics payload and run metadata; the optional HTML report is written by `pipeline.html_report`. For readability, the overview groups the reporting interactions into one message even though console summaries are emitted at several points during execution.

### 6.2.2 Detailed End-to-End Configured Run

The retained detailed view shows the same analysis run with the individual pipeline packages and reporting interactions. Return arrows are omitted because all calls are synchronous and their outputs are assigned to the shared run state.

```mermaid
%%{init: {"theme":"base","sequence":{"messageAlign":"left"},"themeVariables":{"background":"#ffffff","primaryColor":"#e5e7eb","primaryTextColor":"#111827","primaryBorderColor":"#4b5563","lineColor":"#4b5563","secondaryColor":"#f3f4f6","tertiaryColor":"#f7f7f7","actorBkg":"#e5e7eb","actorBorder":"#4b5563","actorTextColor":"#111827","actorLineColor":"#6b7280","signalColor":"#4b5563","signalTextColor":"#111827","labelBoxBkgColor":"#f3f4f6","labelBoxBorderColor":"#6b7280","labelTextColor":"#111827","noteBkgColor":"#f7f7f7","noteBorderColor":"#6b7280","noteTextColor":"#111827","fontFamily":"Arial, sans-serif"}}}%%
sequenceDiagram
    actor Researcher
    participant Main as main.py
    participant Runner as pipeline.runner
    participant RunManager as pipeline.run_manager
    participant Ingestion as ingestion
    participant Representation as representation
    participant Clustering as clustering
    participant Evaluation as evaluation
    participant GapAnalysis as gap_analysis
    participant Reporting as pipeline.reporting
    participant HtmlReport as pipeline.html_report

    Researcher->>Main: start run with optional --config path
    Main->>Runner: run_pipeline(config_path)
    Runner->>RunManager: create run folder and capture console
    Runner->>Runner: load config, build settings, seed, and create run state
    Runner->>RunManager: save config snapshot
    Runner->>Ingestion: load data
    Runner->>Ingestion: validate data
    Runner->>Reporting: print validation passes
    Runner->>Representation: scale data and build embedding
    Runner->>Clustering: run configured clustering method
    Runner->>Evaluation: compute metrics and kNN coverage
    Runner->>Reporting: print run summaries
    Runner->>GapAnalysis: detect gaps and reconstruct suggestions
    Runner->>Evaluation: analytically evaluate extension candidates
    Runner->>Reporting: print final summaries
    Runner->>HtmlReport: write static report.html when enabled
    Runner->>RunManager: save final metrics and run information
```
{: alt="Detailed sequence of a configured run from the researcher through main.py and pipeline.runner to every stage package, reporting and the HTML report"}

**Arrow meaning:** Solid arrows denote synchronous calls or delegated work. Return arrows are intentionally omitted; `runner.py` assigns returned data, models, metrics, and paths to `PipelineRunResult`.

In runtime order, the scenario is:

1. The researcher starts `rgcat` from the terminal or an IDE, optionally supplying a YAML path through `--config`.
2. `main.py` selects the supplied path or `configs/default.yaml` and forwards control to `pipeline.runner`.
3. `RunManager` creates an immutable run directory and captures console output into the run log.
4. The runner loads the YAML config, converts it into `PipelineSettings`, initializes the configured random seeds, creates `PipelineRunResult`, and stores a config snapshot.
5. `ingestion` loads the selected dataset and validates that it is usable.
6. `representation` scales the data and builds the configured embedding.
7. `clustering` groups the embedding and provides the clustering result.
8. `evaluation` computes structural metrics and kNN-based coverage.
9. `gap_analysis` scores candidate gaps and reconstructs geometry suggestions.
10. `evaluation` analytically compares the original embedding with the embedding plus selected gap candidates when enabled, and can add ranked-prefix saturation, geometry-space isolation reduction, and cluster comparison.
11. `reporting` prints readable summaries during the run and ends with the `Evaluation Summary` block.
12. `html_report` writes `report.html` when enabled.
13. `RunManager` saves the final metrics and run metadata. Console logs and plots have already been captured incrementally in the same run directory.

The important architectural point is that `runner.py` controls the order and owns the shared run state, while the stage packages perform the actual analysis work.

### 6.2.3 Nested Representation Branch

The most important branch inside the configured analysis run is the representation stage. The rest of the pipeline depends on whether the resolved path uses PCA, VAE, or the coupled VaDE method.

```mermaid
%%{init: {"theme":"base","themeVariables":{"background":"#ffffff","primaryColor":"#e5e7eb","primaryTextColor":"#111827","primaryBorderColor":"#4b5563","lineColor":"#4b5563","secondaryColor":"#f3f4f6","tertiaryColor":"#f7f7f7","fontFamily":"Arial, sans-serif"}}}%%
flowchart TD
    A["Scaled dataframe available"] --> B{"Resolved representation path"}
    B -->|"pca"| C["Compute PCA embedding directly"]
    B -->|"vae"| D{"vae.mode"}
    B -->|"vade via joint_method"| V{"vade.mode"}
    D -->|"load"| E["Load saved VAE checkpoint and encode"]
    D -->|"train"| F["Train VAE, optionally save checkpoint, then encode"]
    D -->|"tune"| G["Run Optuna tuning, train final VAE, optionally save checkpoint, then encode"]
    V -->|"load"| J["Load saved VaDE checkpoint and encode"]
    V -->|"train"| K["Train VaDE, optionally save checkpoint, then encode"]
    V -->|"tune"| L["Run Optuna tuning, train final VaDE, optionally save checkpoint, then encode"]
    C --> H["Return embedding, metrics, model, and plot data"]
    E --> H
    F --> H
    G --> H
    J --> H
    K --> H
    L --> H

    classDef block fill:#e5e7eb,stroke:#4b5563,color:#111827,stroke-width:1.2px
    classDef decision fill:#f3f4f6,stroke:#6b7280,color:#111827,stroke-width:1.2px
    class A,C,E,F,G,J,K,L,H block
    class B,D,V decision
    linkStyle default stroke:#4b5563,stroke-width:1.3px
```
{: alt="Flowchart of the representation branch: PCA directly, or VAE and VaDE each in load, train or tune mode, all returning embedding, metrics, model and plot data"}

**Arrow meaning:** Arrows denote possible control-flow transitions. Labels on branching arrows identify the configuration value that selects each path.

This branch matters because it changes:

- how long the run takes
- whether PyTorch devices such as CPU, CUDA, or MPS are used
- whether a checkpoint is loaded or written
- which metrics and plots are produced before clustering starts

Despite these differences, `run_embedding()` always provides the same output structure: an embedding, representation metrics, a model object that can be reused later for reconstruction, and representation-specific plot data. VaDE is the special case where `joint_method: "vade"` activates both representation and clustering behavior together, but the downstream contract remains the same.
