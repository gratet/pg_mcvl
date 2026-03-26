# Seville Labour Profile, 2021

This example implements the cross-sectional labour-market profile described in the draft paper for the municipality of Seville.

## Analytical question

How can a single-edition MCVL extract generate a reusable, auditable descriptive profile of a major urban labour market without project-specific data wrangling?

## Inputs

- `mcvl.enrollment`
- `mcvl.person`
- `mcvl.tax_data`
- lookup tables in `lookup.*`

## Construction

- Cohort: workers with at least one employment spell in Seville municipality (`41091`) during 2021.
- Sector group: dominant sector by days with contract in Seville during the year.
- Sector labels are derived from dominant 2-digit CNAE-2009 groups, with `Market services` covering codes `45-53` and `58-82`.
- Education group: collapsed into `Primary or less`, `Secondary`, `Tertiary`, and `Unknown or missing`.
- Immigrant background: foreign birth country and/or non-Spanish nationality.
- Employment-quality indicators:
  - temporality: share of days under temporary contracts,
  - discontinuity proxy: number of sign-ups within the year.
- Earnings proxy: annual labour-related tax retributions when available.

## Outputs

By default the script writes files under `sandbox/example_outputs/seville_labour_profile_2021/`:

- `seville_labour_profile_2021_full.csv`
- `seville_labour_profile_2021_excerpt.csv`
- `seville_labour_profile_2021_diagnostics.csv`
- `seville_labour_profile_2021_paper_table.tex`
- `seville_labour_profile_2021_facets.png`
- `seville_labour_profile_2021_facets.pdf`
- `seville_labour_profile_2021_report.md`

## Run

```bash
docker compose up -d postgis
docker compose exec postgis bash /project/scripts/init-db.sh
bash examples/seville_labour_profile_2021/build_views.sh
python3 examples/seville_labour_profile_2021/build_outputs.py
```

## Intended use in the paper

- Main text: a compact excerpt only.
- Supplementary material or repository: full aggregated table plus diagnostics.

This keeps the example demonstrative rather than letting it dominate the paper.
