# Examples

This directory groups shareable, paper-facing demonstrations built on top of the repository workflows.

The goal is to keep example-specific code separate from the core loading and harmonisation logic under `src/` and `scripts/`.

## Current examples

- `examples/barcelona_longitudinal_mobility_2008_2021/`
  - phased longitudinal Barcelona pipeline with staged materialized views.
- `examples/madrid_metropolitan_dependence_2021/`
  - spatial choropleth example for metropolitan employment dependence on Madrid city.
- `examples/seville_labour_profile_2021/`
  - cross-sectional labour-market profile for Seville with compact and full tabular outputs.

## Conventions

- example-specific SQL, scripts, and reporting code should live inside each example folder;
- `src/template_queries/` should contain reusable SQL patterns distilled from the examples;
- generated outputs should be written to `sandbox/example_outputs/...` by default and are not committed.
