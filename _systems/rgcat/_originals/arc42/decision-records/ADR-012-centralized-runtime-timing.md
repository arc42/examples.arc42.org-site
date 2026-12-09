# ADR-012: Centralized Runtime Timing In Main Orchestration

- Status: Accepted
- Date: 2026-03-03
- Decision: Measure runtime at orchestration level via a shared timing utility (`utils/timing.py`) and keep module implementations free of timing logic.

Major pipeline steps are wrapped in `timed_step(...)` in `main.py`, which prints step duration and returns the unchanged function result plus duration. This keeps timing concerns centralized, preserves module signatures and behavior, and maintains clean separation of concerns.
