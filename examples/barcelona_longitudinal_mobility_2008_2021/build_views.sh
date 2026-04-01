#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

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
