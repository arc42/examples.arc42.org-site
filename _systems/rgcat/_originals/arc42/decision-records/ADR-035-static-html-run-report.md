# ADR-035: Static HTML Run Report

- Status: Accepted
- Date: 2026-05-14
- Decision: Write a dependency-free `report.html` into each successful run folder by default.

The report is a local inspection artifact for method comparison runs. It summarizes the existing run metadata, metrics, evaluation summary, plots, and artifact links without computing new results or replacing the machine-readable files.

A static HTML file was chosen instead of a web app or live dashboard so the feature needs no server, no frontend framework, no CDN, and no additional runtime dependency. `metrics.json`, `config.yaml`, `run_info.yaml`, and `logs.txt` remain the technical sources of truth.
