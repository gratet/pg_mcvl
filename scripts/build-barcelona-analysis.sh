#!/bin/bash
set -euo pipefail

DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<'SQL'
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
  /project/src/queries/1-eligible-bcn-workers-mview.sql
  /project/src/queries/2-sample-bcn-workers-mview.sql
  /project/src/queries/3-sample-taxes-mview.sql
  /project/src/queries/4-sample-groups-mview.sql
  /project/src/queries/5-sample-areas-mview.sql
  /project/src/queries/6-sample-enrollments-mview.sql
  /project/src/queries/6-pension-summary-mview.sql
  /project/src/queries/longitudinal-analysis-on-barna-job-market-mobility-v3.sql
)

for query_file in "${query_files[@]}"; do
  echo "Running ${query_file}"
  psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -f "$query_file"
done

echo "Barcelona analytical materialized views rebuilt."
