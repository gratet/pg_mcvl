# Barcelona Longitudinal Mobility, 2008-2021

This example contains the phased materialized-view pipeline used to build the Barcelona longitudinal labour-market extraction that underpins the project's earlier and extended analytical work.

## Why it lives in `examples/`

This workflow is not a generic reusable query. It is a multi-stage demonstrator with project-specific design choices, benchmark years, and derived materialized views.

The SQL is therefore kept as an example pipeline rather than as a reusable template query.

## Structure

- `sql/`
  - staged materialized-view definitions used by the Barcelona pipeline.
- `sql/archive/`
  - older or exploratory query variants kept for traceability.
- `build_views.sh`
  - rebuilds the Barcelona pipeline in the required order.
- `validate_outputs.sh`
  - runs lightweight validation checks on the resulting views.

## Main outputs

- `barcelona_workers_2008_2021`
- `sample_persons`
- `sample_tax`
- `sample_groups`
- `sample_areas`
- `sample_enrollments`
- `pension_summary`
- `barna_job_market_mobility_2008_2021`

## Run

```bash
bash examples/barcelona_longitudinal_mobility_2008_2021/build_views.sh
bash examples/barcelona_longitudinal_mobility_2008_2021/validate_outputs.sh
```

## Relation to the paper

This example should be described as the repository version of the phased longitudinal extraction logic, not as a reusable template for all MCVL studies.

It should also not be described as a row-for-row reproduction of the published Barcelona modelling sample. The current repository pipeline is a broader demonstrator derived from that earlier extraction logic and extended with a later benchmark year.
