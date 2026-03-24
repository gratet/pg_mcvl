# Data Access and Sharing Boundaries

This repository does not include MCVL microdata. It is intended to accompany authorised research projects that have obtained access to the source files through the relevant institutional procedures.

## Scope

- The repository shares code, schema design, workflow logic, and documentation.
- The repository does not redistribute raw deliveries, database dumps, or row-level analytical extracts.

## Expected use

- Request only the MCVL editions and modules needed for the approved project.
- Keep the authorised raw files outside the repository and mount them through `MCVL_DATA_DIR`.
- Treat any rebuilt PostgreSQL volume as restricted data infrastructure.

## Shareable artefacts

In most restricted-access workflows, the following can be shared more safely than the microdata themselves, subject to local rules and disclosure review:

- container definitions and setup scripts;
- SQL DDL, ETL logic, and analytical queries;
- lookup tables created from public or redistributable materials;
- validation summaries, row counts, and integrity checks;
- aggregated tables, figures, and methodological appendices that have passed disclosure control;
- citation metadata and software documentation.

## Artefacts that should stay out of the repository

- raw MCVL files;
- copied staging files or exports derived from the restricted deliveries;
- PostgreSQL dumps containing person-level data;
- unscreened spatial outputs or small-cell aggregates;
- credentials, access forms, or institution-specific secure paths.

## Recommended repository hygiene

- Keep `.env` local and do not commit it.
- Keep host-mounted restricted data under `MCVL_DATA_DIR`, not inside the git tree.
- Use `docker compose down -v` when retention rules require deleting local reconstructed state.
- Review outputs before sharing them externally, especially territorial or subgroup summaries.

## Relation to reproducibility

For this project, reproducibility is achieved by sharing the reconstruction recipe: schemas, mappings, transformations, validation routines, and execution environment. Independent reruns require renewed authorised access to the source files.
