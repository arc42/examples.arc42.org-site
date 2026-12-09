# ADR-027: Unified Repository and Project Root

- Status: Accepted
- Date: 2026-03-26
- Decision: Remove the extra `rgcat/` wrapper and make the Git repository root the project root with a hard cutover and no compatibility layer.

This simplifies setup, documentation, licensing, and future publication by using one standard root for code, configs, docs, and metadata. Historical generated run artifacts are preserved unchanged, even if they still contain old absolute paths or earlier `rgcat/` path references.
