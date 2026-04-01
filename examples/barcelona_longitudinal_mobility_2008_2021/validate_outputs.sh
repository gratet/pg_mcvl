#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

docker compose --project-directory "$ROOT_DIR" exec -T postgis psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<'SQL'
SELECT *
FROM (
  SELECT 'barcelona_workers_2008_2021' AS object_name, COUNT(*) AS rows, COUNT(DISTINCT ipf) AS distinct_ipf
  FROM barcelona_workers_2008_2021
  UNION ALL
  SELECT 'sample_persons', COUNT(*), COUNT(DISTINCT ipf)
  FROM sample_persons
  UNION ALL
  SELECT 'sample_tax', COUNT(*), COUNT(DISTINCT ipf)
  FROM sample_tax
  UNION ALL
  SELECT 'sample_groups', COUNT(*), COUNT(DISTINCT ipf)
  FROM sample_groups
  UNION ALL
  SELECT 'sample_areas', COUNT(*), COUNT(DISTINCT ipf)
  FROM sample_areas
  UNION ALL
  SELECT 'sample_enrollments', COUNT(*), COUNT(DISTINCT ipf)
  FROM sample_enrollments
  UNION ALL
  SELECT 'pension_summary', COUNT(*), COUNT(DISTINCT ipf)
  FROM pension_summary
  UNION ALL
  SELECT 'barna_job_market_mobility_2008_2021', COUNT(*), COUNT(DISTINCT ipf)
  FROM barna_job_market_mobility_2008_2021
) AS counts
ORDER BY object_name;

SELECT 'duplicate_ipf_in_final_view' AS check_name, COUNT(*) AS failing_rows
FROM (
  SELECT ipf
  FROM barna_job_market_mobility_2008_2021
  GROUP BY ipf
  HAVING COUNT(*) > 1
) AS duplicates;

SELECT 'null_ipf_in_final_view' AS check_name, COUNT(*) AS failing_rows
FROM barna_job_market_mobility_2008_2021
WHERE ipf IS NULL;
SQL
