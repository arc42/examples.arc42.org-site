# ADR-016: Configurable Scaling Strategy

- Status: Accepted
- Date: 2026-03-13
- Decision: Make representation scaling configurable via `representation.scaling_strategy`, supporting `standard`, `minmax`, and `none`, while keeping one consistent scaler interface for downstream steps.

Standard scaling remains the default baseline, but alternative strategies can now be selected without changing pipeline code. The scaler module always returns transformed data plus an object with `inverse_transform`, including an identity scaler for `none`, so later modules do not need scaling-specific branches.
