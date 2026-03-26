# Madrid Metropolitan Dependence, 2021

This example turns the materialized view `madrid_city_employment_residence_2021` into a choropleth and a short markdown report.

## Analytical question

How dependent is each MCVL-compatible residential spatial unit within the province of Madrid on employment located in the municipality of Madrid (`28079`)?

The indicator mapped is:

- share of sampled employed residents in each spatial unit who had at least one employment spell in the municipality of Madrid during 2021.

## Inputs

- `geo.mcvl_spatial_unit_year`
- `mcvl.person`
- `mcvl.enrollment`
- SQL definitions in `examples/madrid_metropolitan_dependence_2021/sql/`

## Outputs

By default the script writes files under `sandbox/example_outputs/madrid_metropolitan_dependence_2021/`:

- `madrid_metropolitan_dependence_2021.png`
- `madrid_metropolitan_dependence_2021.pdf`
- `madrid_metropolitan_dependence_2021_report.md`
- `madrid_metropolitan_dependence_2021_summary.csv`

You can override the destination with `--output-dir`.

## Run

First ensure the database, spatial layer, and example materialized view exist:

```bash
docker compose up -d postgis
docker compose exec postgis bash /project/scripts/init-db.sh
python3 scripts/load_ign_admin_units.py
python3 scripts/load_ine_population.py --start-year 2022 --end-year 2022
docker compose exec postgis bash /project/scripts/build-mcvl-geography.sh 40000 1
bash examples/madrid_metropolitan_dependence_2021/build_views.sh
```

Then build the map and report from the host:

```bash
python3 examples/madrid_metropolitan_dependence_2021/build_outputs.py --build-view
```

If the materialized view already exists, omit `--build-view`.

## Notes

- `28000` corresponds to the disclosure-aware aggregation of municipalities with population at or below 40,000.
- The map adds only minimal toponymy, with leader lines, to keep the figure legible in article-sized layouts.
- The denominator excludes residents without any labour-affiliation spell in 2021.
- The script uses host-side Python plus direct PostgreSQL access, so it works without `pgAdmin`.
