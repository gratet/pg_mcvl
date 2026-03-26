# Examples

This directory groups shareable, paper-facing demonstrations built on top of the repository workflows.

The goal is to keep example-specific code separate from the core loading and harmonisation logic under `src/` and `scripts/`.

## Current examples

- `examples/madrid_metropolitan_dependence_2021/`
  - spatial choropleth example for metropolitan employment dependence on Madrid city.

## Conventions

- example SQL that defines reusable analytical tables should live in `src/queries/`;
- example folders should contain the code needed to turn those analytical outputs into maps, figures, or lightweight reports;
- generated outputs should be written to `sandbox/example_outputs/...` by default and are not committed.
