#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

docker compose --project-directory "$ROOT_DIR" exec -T postgis psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<'SQL'
DO $$
DECLARE
  missing_person int[];
  missing_enrollment int[];
  missing_enrollment_for_groups int[];
  missing_tax int[];
BEGIN
  IF to_regclass('mcvl.person') IS NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires table mcvl.person';
  END IF;
  IF to_regclass('mcvl.enrollment') IS NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires table mcvl.enrollment';
  END IF;
  IF to_regclass('mcvl.tax_data') IS NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires table mcvl.tax_data';
  END IF;
  IF to_regclass('mcvl.pension') IS NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires table mcvl.pension';
  END IF;

  SELECT array_agg(req ORDER BY req)
  INTO missing_person
  FROM unnest(ARRAY[2008, 2013, 2019, 2021]) AS req
  WHERE NOT EXISTS (
    SELECT 1 FROM mcvl.person p WHERE p.dataset = req LIMIT 1
  );

  IF missing_person IS NOT NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires mcvl.person datasets 2008, 2013, 2019, 2021; missing %', missing_person;
  END IF;

  SELECT array_agg(req ORDER BY req)
  INTO missing_enrollment
  FROM unnest(ARRAY[2008, 2013, 2019, 2021]) AS req
  WHERE NOT EXISTS (
    SELECT 1 FROM mcvl.enrollment e WHERE e.dataset = req LIMIT 1
  );

  IF missing_enrollment IS NOT NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires mcvl.enrollment datasets 2008, 2013, 2019, 2021; missing %', missing_enrollment;
  END IF;

  SELECT array_agg(req ORDER BY req)
  INTO missing_enrollment_for_groups
  FROM unnest(ARRAY[2009]) AS req
  WHERE NOT EXISTS (
    SELECT 1 FROM mcvl.enrollment e WHERE e.dataset = req LIMIT 1
  );

  IF missing_enrollment_for_groups IS NOT NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline currently derives 2008 sector groupings from mcvl.enrollment dataset 2009; missing %', missing_enrollment_for_groups;
  END IF;

  SELECT array_agg(req ORDER BY req)
  INTO missing_tax
  FROM unnest(ARRAY[2008, 2013, 2019, 2021]) AS req
  WHERE NOT EXISTS (
    SELECT 1 FROM mcvl.tax_data t WHERE t.dataset = req LIMIT 1
  );

  IF missing_tax IS NOT NULL THEN
    RAISE EXCEPTION 'Barcelona pipeline requires mcvl.tax_data datasets 2008, 2013, 2019, 2021; missing %', missing_tax;
  END IF;
END
$$;
SQL

docker compose --project-directory "$ROOT_DIR" exec -T postgis psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<'SQL'
DROP MATERIALIZED VIEW IF EXISTS barna_job_market_mobility_2008_2021;
DROP MATERIALIZED VIEW IF EXISTS pension_summary;
DROP MATERIALIZED VIEW IF EXISTS sample_enrollments;
DROP MATERIALIZED VIEW IF EXISTS sample_areas;
DROP MATERIALIZED VIEW IF EXISTS sample_groups;
DROP MATERIALIZED VIEW IF EXISTS sample_tax;
DROP MATERIALIZED VIEW IF EXISTS sample_persons;
DROP MATERIALIZED VIEW IF EXISTS barcelona_workers_2008_2021;
SQL

query_files=(
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/1-eligible-bcn-workers-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/2-sample-bcn-workers-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/3-sample-taxes-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/4-sample-groups-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/5-sample-areas-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/6-sample-enrollments-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/6-pension-summary-mview.sql
  /project/examples/barcelona_longitudinal_mobility_2008_2021/sql/longitudinal-analysis-on-barna-job-market-mobility-v3.sql
)

for query_file in "${query_files[@]}"; do
  echo "Running ${query_file}"
  docker compose --project-directory "$ROOT_DIR" exec -T postgis psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -f "$query_file"
done

echo "Barcelona analytical materialized views rebuilt."
