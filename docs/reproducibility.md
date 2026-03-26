# Reproducibility Guide

This repository is designed to support reproducible reconstruction of MCVL-based analytical datasets in restricted-access environments. Reproducibility here means rebuilding the same database structure, transformations, and derived views under renewed authorisation; it does not mean redistributing the microdata.

## What you need

- Docker Engine or Docker Desktop with `docker compose` support.
- Authorised access to the relevant MCVL raw deliveries.
- A local checkout of this repository.
- Enough disk space for the PostgreSQL volume and the raw source files.

## 1. Configure the raw-data mount

Create a local `.env` file from `.env.example`:

```bash
cp .env.example .env
```

Set `MCVL_DATA_DIR` to the host directory that contains the restricted raw files.

- Inside the containers, that directory is mounted as `/data`.
- The loader expects the source files under `/data/mcvl`.
- On Windows, use forward slashes, for example `C:/Users/name/restricted-data`.

Expected host layout:

```text
<MCVL_DATA_DIR>/
`-- mcvl/
    |-- ... raw MCVL files ...
```

## 2. Start the services

From the repository root:

```bash
docker compose up -d
```

This starts:

- PostgreSQL/PostGIS on `localhost:5432`
- pgAdmin on `localhost:5050`

## 3. Initialise schemas and helper functions

```bash
docker compose exec postgis bash /project/scripts/init-db.sh
```

This step creates the lookup schema, partitioned master tables, helper functions, and indexing routines used by the loaders.

## 4. Load one or more MCVL waves

Load a full wave:

```bash
docker compose exec postgis bash /project/scripts/load-wave.sh 2021
```

Load selected tables only:

```bash
docker compose exec postgis bash /project/scripts/load-wave.sh 2021 person enrollment tax_data
```

The loader imports data into edition-specific schemas such as `mcvl2021` and then attaches the resulting tables as partitions of the master tables in schema `mcvl`.

## 5. Rebuild the Barcelona analytical pipeline

```bash
docker compose exec postgis bash /project/scripts/build-barcelona-analysis.sh
```

This recreates the materialized views in the required order and rebuilds the current Barcelona demonstrator pipeline.

## 6. Run validation checks

```bash
docker compose exec postgis bash /project/scripts/validate-barcelona-analysis.sh
```

The validation script reports:

- row counts for the main materialized views;
- distinct `ipf` counts;
- duplicate-person checks in the final analytical view;
- null-identifier checks in the final analytical view.

These checks are intentionally simple, shareable, and rerunnable.

## 7. Optional bulk-load profile

For heavy imports, the repository also includes `docker-compose.data-load.yml`.

```bash
docker compose -f docker-compose.data-load.yml up -d
```

This profile:

- exposes PostgreSQL on `localhost:5433`;
- omits pgAdmin to reduce overhead;
- runs `init-data-load.sh` during first database initialisation.

During that first initialisation, the profile applies PostgreSQL tuning and runs the same schema/setup logic used by `scripts/init-db.sh`.

It is best treated as a local-use or experimental profile for faster ingestion work.

## 8. Optional spatial layer

The repository includes an optional `geo` schema for disclosure-aware spatial demonstrations.

Load current administrative geometry from the CNIG bulk download on the host:

```bash
python3 scripts/load_ign_admin_units.py
```

By default the script discovers the latest SHAPE download from the CNIG catalog and imports the municipal polygons from the BDLJE ZIP. You can also point it to a previously downloaded ZIP with `--zip-path`.

Load annual municipal population from INE on the host:

```bash
python3 scripts/load_ine_population.py --start-year 2004
```

Build the MCVL-aware spatial units inside the container:

```bash
docker compose exec postgis bash /project/scripts/build-mcvl-geography.sh
```

Run a light validation summary:

```bash
docker compose exec postgis bash /project/scripts/validate-mcvl-geography.sh
```

Validate one MCVL edition against the codes actually observed in the data:

```bash
docker compose exec postgis bash /project/scripts/validate-mcvl-geography.sh --dataset 2021
```

Build the first Madrid-focused choropleth demo:

```bash
bash examples/madrid_metropolitan_dependence_2021/build_views.sh
python3 examples/madrid_metropolitan_dependence_2021/build_outputs.py
```

By default the rendered outputs are written to `sandbox/example_outputs/madrid_metropolitan_dependence_2021/`.

Build the Seville cross-sectional labour-profile demo:

```bash
bash examples/seville_labour_profile_2021/build_views.sh
python3 examples/seville_labour_profile_2021/build_outputs.py
```

By default the exported outputs are written to `sandbox/example_outputs/seville_labour_profile_2021/`.

For details on the data model, disclosure rule, province-rest dissolves, and limitations around historical boundaries, see `docs/spatial-layer.md`.

## 9. Access and inspection

You can inspect the database with either:

- `psql` inside the container;
- pgAdmin at `http://localhost:5050`;
- any PostgreSQL client configured against the local port.

## 10. Teardown and secure cleanup

To stop the services while keeping the database volume:

```bash
docker compose down
```

If your authorisation or retention rules require complete removal of the reconstructed database state:

```bash
docker compose down -v
```

Use `-v` with care: it deletes the PostgreSQL and pgAdmin volumes.

## Cross-platform notes

- Run all commands from the repository root.
- The `docker compose exec ... bash /project/scripts/...` pattern works on Linux, macOS, and Windows as long as Docker can mount the configured host directory.
- On Windows, make sure the drive containing `MCVL_DATA_DIR` is shared with Docker Desktop.
- The host does not need `make`; all workflow logic is versioned inside the repository.

## What can usually be shared

Even in restricted-access settings, the following artefacts are usually shareable, subject to institutional rules:

- container configuration and environment documentation;
- schema definitions and partitioning strategy;
- loader scripts, mappings, and helper SQL;
- validation logs and non-disclosive aggregate outputs;
- methodological documentation explaining reconstruction decisions.

Raw MCVL files, row-level extracts, and unscreened outputs should remain outside the repository.
