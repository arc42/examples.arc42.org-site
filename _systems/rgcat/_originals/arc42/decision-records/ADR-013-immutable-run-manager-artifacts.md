# ADR-013: Immutable Run Manager Artifacts

- Status: Accepted
- Date: 2026-03-03
- Decision: Centralize run artifact management in `pipeline/run_manager.py` and keep all domain modules free of filesystem responsibilities.

Each execution now creates an immutable run folder (`runs/YYYYMMDD_HHMMSS/`) containing config snapshot, run metadata, metrics, full console log, and plots. `main.py` orchestrates persistence through RunManager, while module logic remains focused on computation only.
