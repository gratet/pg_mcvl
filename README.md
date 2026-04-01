# pg_mcvl

`pg_mcvl` is an accompanying reproducible harmonisation framework for rebuilding comparable analytical views from restricted-access editions of the Spanish MCVL (`Muestra Continua de Vidas Laborales`, Continuous Sample of Working Lives).

The repository accompanies academic work based on MCVL and focuses on a specific methodological gap in the literature: making the reconstruction workflow behind MCVL-based research more transparent, inspectable, and reusable. Rather than redistributing confidential microdata, it shares the database structure, edition-aware import logic, mapping and cleaning decisions, indexing routines, and SQL extraction steps used to turn raw MCVL deliveries into comparable analytical datasets.

The current repository demonstrates this approach through implemented loaders for multiple MCVL modules and a longitudinal analytical extract centered on Barcelona.

## What this repository provides

- A Dockerized PostgreSQL/PostGIS environment for reproducible local MCVL work.
- Master tables in schema `mcvl`, partitioned by wave/year.
- Year-aware SQL loaders for the main MCVL modules.
- Lookup tables and helper functions for harmonisation and cleaning.
- An optional `geo` schema for disclosure-aware spatial units derived from official geometry and annual municipal population.
- Indexing functions to prepare imported waves for querying.
- Reusable SQL extractions and materialized views that demonstrate the workflow on a real case.

## What this repository does not provide

- No MCVL microdata are distributed here.
- Access to the raw data remains subject to the original access conditions and confidentiality rules.
- This is not yet a one-command production pipeline; some setup steps remain manual.
- The current release is centered on the MCVL case and one fully implemented analytical pipeline, even though the underlying design is intended to support reuse across authorised projects.

## Why this repository exists

The MCVL has already been widely used in research on labor-market trajectories, pensions, inequality, migration, and health. What is less often shared in reusable form is the reconstruction layer required to work with restricted administrative microdata across many editions.

This repository contributes on that margin. It provides a transparent implementation of how MCVL editions can be loaded into PostgreSQL, harmonised across changing yearly layouts, and transformed into analysis-ready views that authorised researchers can inspect, adapt, and rerun under renewed access.

## Repository structure

```text
.
|-- docker-compose.yml
|-- docker-compose.data-load.yml
|-- examples/        # paper-facing demonstrations and staged example pipelines
|-- src/
|   |-- ddl/         # master schemas and partitioned tables
|   |-- functions/   # helper and indexing functions
|   |-- import/      # year-specific import scripts
|   `-- template_queries/  # reusable SQL patterns derived from the examples
|-- res/lookup/      # lookup tables used during loading/interpretation
|-- scripts/         # helper scripts for setup, loading, rebuilds, validation
`-- docs/            # supporting documentation and external references
```

## Local configuration

Before starting the containers, create a local `.env` file based on `.env.example` and set `MCVL_DATA_DIR` to the directory that contains the restricted raw deliveries.

- Inside the containers, that host directory is mounted as `/data`.
- The loader expects the raw files under `/data/mcvl`.
- On Windows, prefer forward slashes in the configured path, for example `C:/Users/name/restricted-data`.
- If `MCVL_DATA_DIR` is not set, Docker Compose falls back to `./data` and creates that local directory automatically.

## Supported modules and coverage

| Module | Coverage inferred from loaders |
| --- | --- |
| `person` | 2004; 2005-2022 |
| `enrollment` | 2004; 2005-2007; 2008; 2009; 2010-2012; 2013-2020; 2021-2022 |
| `contribution_1_9` / `contribution_10_12` | 2004; 2005-2012; 2013-2022 |
| `contribution_13` | 2004-2008; 2009-2012; 2013-2022 |
| `pension` | 2004; 2005; 2006; 2007-2008; 2009-2012; 2013-2015; 2016; 2017-2020; 2021-2022 |
| `cohabitating` | 2005-2022 |
| `tax_data` | 2006-2014; 2015; 2016; 2017-2022 |

## Expected raw file families

The loader script searches raw files under `/data/mcvl` inside the container and matches them by filename pattern.

| Loader argument | Expected filename token |
| --- | --- |
| `person` | `PERSONAL` |
| `enrollment` | `AFILIAD` |
| `contribution_1_9` | `COTIZA[1-9]_CDF` |
| `contribution_10_12` | `COTIZA1[0-2]_CDF` |
| `contribution_13` | `COTIZA13_CDF` |
| `pension` | `PRESTAC` |
| `cohabitating` | `CONVIVIR` |
| `tax_data` | `FISCAL` |

## Current workflow

### 1. Start the database services

The main Docker compose file starts PostgreSQL/PostGIS and pgAdmin.

```bash
docker compose up -d
```

By default, PostgreSQL is exposed on `localhost:5432` and pgAdmin on `localhost:5050`.

### 2. Initialize schemas, master tables, and helper functions

Run the bundled setup script inside the container.

```bash
docker compose exec postgis bash /project/scripts/init-db.sh
```

### 3. Load one or more MCVL waves

Example for a full wave load:

```bash
docker compose exec postgis bash /project/scripts/load-wave.sh 2021
```

Example for selected tables only:

```bash
docker compose exec postgis bash /project/scripts/load-wave.sh 2021 person enrollment tax_data
```

The loader creates per-wave tables in schemas such as `mcvl2021`, imports staging data, normalises selected fields, and then attaches the imported tables as partitions of the master tables in schema `mcvl`.

### 4. Build the materialized views used in the case study

The current analytical pipeline is order-dependent, so the repository includes a helper script that recreates the views in the required sequence.

```bash
bash examples/barcelona_longitudinal_mobility_2008_2021/build_views.sh
```

### 5. Run basic validation checks

```bash
bash examples/barcelona_longitudinal_mobility_2008_2021/validate_outputs.sh
```

## Analytical outputs currently included

The phased SQL in `examples/barcelona_longitudinal_mobility_2008_2021/sql/` creates the following materialized views:

- `barcelona_workers_2008_2021`: eligible worker universe for the case study.
- `sample_persons`: demographic and background variables across benchmark years.
- `sample_tax`: family structure, disability, and income summaries.
- `sample_groups`: employment-regime, contract, and sectoral exposure summaries.
- `sample_areas`: spatial exposure summaries based on workplace location.
- `sample_enrollments`: counts of enrollment episodes by benchmark year.
- `pension_summary`: annualized pension summaries.
- `barna_job_market_mobility_2008_2021`: final joined analysis table.

The currently implemented Barcelona pipeline extends an earlier 2008/2013/2019 extraction developed for previously published work by adding a later benchmark year and packaging the staged reconstruction logic directly in the repository.

## Optional spatial layer

The repository also includes a separate `geo` schema for spatial demonstrators and map-ready outputs.

- current municipal geometry is loaded separately from the restricted MCVL facts;
- annual municipal population is used to decide whether a municipality remains individually identifiable or is grouped into province-rest;
- grouped province-rest areas use the official MCVL pattern `pp000` and are built as dissolved `MULTIPOLYGON` geometries;
- MCVL code `00000` is treated as non-mappable.

The spatial layer is documented in `docs/spatial-layer.md` and is intentionally stored outside the `mcvl` yearly partitions to avoid duplicating geometry across editions. It also includes a dataset-specific validation workflow that compares expected codes with those actually observed in one MCVL edition.

## Reproducibility without redistribution

In this project, reproducibility does not mean publishing restricted microdata. It means publishing the reconstruction logic needed to rebuild comparable analytical views when access is granted again.

The shareable research artefact is therefore the combination of:

- container configuration and execution environment;
- schema definitions and partitioning strategy;
- edition-aware import templates and cleaning logic;
- lookup tables and transformation conventions;
- SQL extractions, derived analytical views, and validation-oriented rebuild scripts.

This framing is especially relevant for confidential administrative microdata, where raw files and intermediate research datasets may not be retained or redistributed after a project ends.

## Key implementation choices

- The database model uses partitioned master tables in schema `mcvl` and per-wave schemas such as `mcvl2008` or `mcvl2021`.
- Year-specific SQL scripts handle schema drift across MCVL releases.
- `mcvl.to_valid_date()` is used to coerce malformed or partial dates into usable PostgreSQL dates.
- Monetary variables are converted from cent-based raw encodings where needed.
- Lookup tables in `res/lookup/` make encoded administrative values easier to interpret.

## Limitations and current assumptions

- The repository assumes access to restricted MCVL data and therefore cannot be run end-to-end without authorised source files.
- The compose files now use a configurable host-data mount via `MCVL_DATA_DIR`, but local adaptation may still be needed depending on each authorised environment.
- `docker-compose.data-load.yml` should be treated as experimental/local-use configuration.
- Documentation is improving, but the repository still reflects an active research workflow rather than a polished software release.

## Suggested use in a paper or replication package

This repository is best described as the accompanying reconstruction artefact for a methodological paper on reproducible harmonisation of restricted-access administrative microdata. Its contribution is to document and share the computational layer of the project: data model, ingestion logic, harmonisation steps, and analysis SQL.

That framing is more accurate than presenting it as an open data release or as a universal MCVL toolkit.

## Further documentation

- `docs/reproducibility.md`: cross-platform setup, loading, rebuild, validation, and teardown workflow.
- `docs/data-access.md`: boundaries for sharing code, outputs, and restricted inputs.
- `docs/spatial-layer.md`: structure and loading workflow for the optional geography layer.
- `examples/README.md`: shareable example workflows for maps and lightweight reports.
- `src/template_queries/`: reusable SQL patterns distilled from the examples.
- `examples/barcelona_longitudinal_mobility_2008_2021/`: phased longitudinal Barcelona pipeline with staged materialized views.
- `examples/madrid_metropolitan_dependence_2021/`: first spatial demo, including SQL, plotting code, and report-generation logic.
- `examples/seville_labour_profile_2021/`: cross-sectional labour-market profile example for Seville with compact and full tabular outputs.
- `CITATION.cff`: citation metadata for the repository.
- `LICENSE`: GPL-3.0 terms for code reuse and redistribution.
