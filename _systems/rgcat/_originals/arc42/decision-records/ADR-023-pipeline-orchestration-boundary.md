# ADR-023: Pipeline Orchestration Boundary

- Status: Accepted
- Date: 2026-03-19
- Decision: Centralize end-to-end pipeline orchestration in a dedicated `pipeline` package and keep `main.py` as a thin CLI wrapper.

The runner now owns `RunManager`, timing, plot contexts, and artifact persistence, while reporting is split into a dedicated reporting layer and compute modules remain computation-focused. This preserves the current logs, saved artifacts, and runtime behavior while making the orchestration boundary easier to maintain and test.
