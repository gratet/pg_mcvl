# Template Queries

This directory contains reusable SQL templates derived from the project examples.

They are not drop-in executable files. Instead, they provide starting patterns that can be adapted to other MCVL projects by replacing the placeholder tokens and revising the grouping logic.

## Included templates

- `city_workplace_cohort.sql`
  - identify a city-specific worker cohort from annual enrollment data.
- `cross_sectional_labour_profile.sql`
  - aggregate a city cohort by sector and education, adding temporality and continuity indicators.
- `disclosure_aware_city_choropleth.sql`
  - join MCVL-compatible spatial units to a city-based employment indicator.
- `longitudinal_benchmark_panel.sql`
  - build a longitudinal worker panel around benchmark years and staged derived views.

## Placeholder convention

Template files use placeholders such as `{{DATASET_YEAR}}`, `{{CITY_CODE}}`, `{{START_DATE}}`, and `{{END_DATE}}`.

These should be replaced manually or through your own parameterisation workflow before execution.
