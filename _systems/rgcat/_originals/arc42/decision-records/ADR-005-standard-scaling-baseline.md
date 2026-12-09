# ADR-005: Standard Scaling Baseline

- Status: Accepted
- Date: 2026-02-28
- Decision: Use `StandardScaler` as the initial representation preprocessing baseline.

The first scaling implementation mirrors the reference notebook approach while staying lightweight. The scaler function returns both scaled data and the fitted scaler object to support later transform and inverse-transform steps.
