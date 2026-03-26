# Spatial Layer Design

This repository now includes an optional `geo` schema designed to support disclosure-aware spatial analysis with MCVL.

## Why a separate schema

The spatial layer is stored outside the `mcvl` partitioned fact tables.

- `mcvl.*` stores restricted administrative microdata.
- `geo.*` stores public geometry, annual population thresholds, and MCVL-aware spatial units derived from them.

This avoids repeating the same municipality geometry inside every annual MCVL partition and keeps the public spatial reference layer conceptually separate from the restricted facts.

## Core design

The implementation separates three problems that should not be conflated:

1. official administrative geometry;
2. annual municipality population used to decide whether a municipality is individually identifiable in MCVL;
3. MCVL-specific spatial units observed in a given edition.

### Tables

- `geo.admin_unit_source_import`
  - staging table for current administrative units imported from IGN/CNIG.
- `geo.admin_unit_version`
  - normalized geometry versions.
  - the schema supports historical versions through `valid_from` and `valid_to`, even though the loader currently imports only a current snapshot.
- `geo.population_year`
  - annual municipal population from the INE `DPOP` series.
- `geo.mcvl_municipality_resolution_year`
  - per dataset and municipality, records whether the municipality is individually disclosed (`> 40,000`) or grouped into province-rest.
- `geo.mcvl_spatial_unit_year`
  - final MCVL-aware map units by dataset and code, ready for spatial joins and choropleths.

### Views

- `geo.admin_unit_latest`
  - latest available geometry version per unit.
- `geo.mcvl_observed_location_codes`
  - distinct location codes observed in `mcvl.person.habitual_residence` and `mcvl.enrollment.cc_address`.
- `geo.mcvl_observed_location_code_coverage`
  - join between observed codes and built spatial units, useful for validation.

## MCVL code logic implemented

According to the MCVL content guide:

- municipalities with more than `40,000` inhabitants are identifiable by their 5-digit INE municipality code;
- municipalities with population equal to or below `40,000` are grouped into a single code formed by the 2-digit province code plus `000`;
- `00000` means no valid Spanish municipality code is available.

This means that `28000`, `08000`, and similar codes should be interpreted as province-rest units, while codes such as `08200` remain ordinary 5-digit municipality codes even though they also end in zeroes.

The current build process therefore creates:

- one `MULTIPOLYGON` row per disclosed municipality and dataset;
- one dissolved `MULTIPOLYGON` per province-rest code and dataset;
- one non-spatial placeholder row for `00000`.

## Geometry sources

### Current implementation

The preferred loader uses the CNIG bulk download for administrative limits and units:

- catalog page: `https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos`
- content used by the script: current municipal polygon shapefiles from the BDLJE ZIP
- license: `CC BY 4.0 ign.es`

The import script keeps municipality geometries and derives province geometries by dissolving municipality polygons. Province-rest geometries are then created by dissolving the municipalities that fall below the disclosure threshold in each year.

### Important limitation

The current IGN/CNIG loader provides a current boundary snapshot, not a complete annual historical boundary archive. The schema is prepared for historical geometry versions, but the current scripts do not reconstruct them automatically.

That means:

- annual population thresholds are year-specific;
- MCVL disclosure-aware aggregation is year-specific;
- geometry is currently based on the latest imported municipal boundaries unless historical versions are loaded later.

For many demonstrator use cases this is acceptable, especially single-edition choropleths. For strict longitudinal boundary consistency, historical municipal geometries would need to be loaded into `geo.admin_unit_version` with valid time intervals.

## Population-year offset

The build function accepts a `population_year_offset` parameter.

Default: `1`

Reason:

- MCVL editions are referenced by dataset year;
- some territorial variables are recorded as of extraction time, typically the following year;
- using `dataset + 1` is often a better approximation for the disclosure threshold behind the released code values.

Example:

- MCVL dataset `2021`
- default population year used for thresholding: `2022`

If a different alignment is preferred, rebuild the layer with another offset.

## Loading workflow

### 1. Load current administrative units from IGN/CNIG

Run on the host machine:

```bash
python3 scripts/load_ign_admin_units.py
```

This requires `ogr2ogr` in the host environment.

The script:

- discovers the latest SHAPE download in the CNIG catalog;
- downloads the ZIP unless `--zip-path` is provided;
- extracts the peninsula/Balearic/Ceuta/Melilla and Canary municipal polygon shapefiles;
- reprojects both blocks to `EPSG:4258`;
- normalizes them into `geo.admin_unit_source_import` and `geo.admin_unit_version`.

### 2. Load annual municipal populations from INE

Run on the host machine:

```bash
python3 scripts/load_ine_population.py --start-year 2004
```

### 3. Build the MCVL-aware spatial units

Run inside the database container:

```bash
docker compose exec postgis bash /project/scripts/build-mcvl-geography.sh
```

Optional arguments:

```bash
docker compose exec postgis bash /project/scripts/build-mcvl-geography.sh 40000 1
```

- first argument: disclosure threshold
- second argument: population-year offset

### 4. Validate coverage against the loaded MCVL codes

```bash
docker compose exec postgis bash /project/scripts/validate-mcvl-geography.sh
```

Validate one edition against the codes actually observed in residence and workplace variables:

```bash
docker compose exec postgis bash /project/scripts/validate-mcvl-geography.sh --dataset 2021
```

Optional source restriction:

```bash
docker compose exec postgis bash /project/scripts/validate-mcvl-geography.sh --dataset 2021 --code-source person
docker compose exec postgis bash /project/scripts/validate-mcvl-geography.sh --dataset 2021 --code-source workplace
```

This comparison helps check whether the expected annual MCVL-aware code universe matches the distinct codes that really appear in one edition.

### 5. Build the first choropleth demo

```bash
bash examples/madrid_metropolitan_dependence_2021/build_views.sh
python3 examples/madrid_metropolitan_dependence_2021/build_outputs.py
```

This creates `madrid_city_employment_residence_2021`, a Madrid-focused choropleth layer that maps, within the province of Madrid, the share of sampled employed residents who had at least one employment spell in the municipality of Madrid (`28079`) during 2021.

The example-specific folder `examples/madrid_metropolitan_dependence_2021/` also includes code to export a PNG/PDF choropleth and a short markdown report with minimal toponymy, leader-line labels, a Spain-context inset, and discrete interval legends. By default the outputs are written under `sandbox/example_outputs/madrid_metropolitan_dependence_2021/`.

## Example join pattern

For a choropleth based on residence codes in one edition:

```sql
SELECT
    g.dataset,
    g.mcvl_code,
    g.label,
    g.area_kind,
    g.geom,
    COUNT(*) AS persons
FROM geo.mcvl_spatial_unit_year g
JOIN mcvl.person p
    ON p.dataset = g.dataset
   AND p.habitual_residence = g.mcvl_code
WHERE g.dataset = 2021
  AND g.area_kind <> 'unknown_or_nonresident'
GROUP BY g.dataset, g.mcvl_code, g.label, g.area_kind, g.geom;
```

The same pattern can be applied to workplace codes using `mcvl.enrollment.cc_address`.

## First demo included

The first spatial demonstrator included in the repository is:

- `examples/madrid_metropolitan_dependence_2021/sql/madrid_city_employment_residence_2021.sql`
- `examples/madrid_metropolitan_dependence_2021/sql/madrid_population_reference_2022.sql`

It is designed as a simple metropolitan example:

- residence is mapped through the disclosure-aware `geo.mcvl_spatial_unit_year` layer;
- employment in Madrid city is identified through `mcvl.enrollment.cc_address = '28079'` in dataset `2021`;
- the mapped denominator is the number of residents with at least one labour-affiliation spell anywhere in 2021;
- the final figure adds a population-reference panel and a Spain-context inset to help locate the case-study region;
- the final materialized view stores a ready-to-plot `MULTIPOLYGON` geometry in `EPSG:4326`.

## What to improve later

- load historical boundary versions into `geo.admin_unit_version`;
- add explicit municipality lineage or crosswalk tables for mergers, splits, and code changes;
- create stable analysis zones for longitudinal spatial comparison across boundary changes;
- move hardcoded territorial lists from ad hoc SQL into reusable spatial or lookup tables.
