#!/bin/bash
set -euo pipefail

DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"
DATASET=""
CODE_SOURCE="all"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dataset)
      DATASET="$2"
      shift 2
      ;;
    --code-source)
      CODE_SOURCE="$2"
      shift 2
      ;;
    *)
      echo "Usage: bash /project/scripts/validate-mcvl-geography.sh [--dataset YEAR] [--code-source all|person|workplace]"
      exit 1
      ;;
  esac
done

case "$CODE_SOURCE" in
  all)
    SQL_CODE_SOURCE="all"
    ;;
  person)
    SQL_CODE_SOURCE="person.habitual_residence"
    ;;
  workplace)
    SQL_CODE_SOURCE="enrollment.cc_address"
    ;;
  *)
    echo "Invalid code source: $CODE_SOURCE"
    echo "Use one of: all, person, workplace"
    exit 1
    ;;
esac

if [ -z "$DATASET" ]; then
psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" <<'SQL'
SELECT
    dataset,
    population_year,
    population_year_offset,
    area_kind,
    COUNT(*) AS spatial_units
FROM geo.mcvl_spatial_unit_year
GROUP BY dataset, population_year, population_year_offset, area_kind
ORDER BY dataset, area_kind;

SELECT
    dataset,
    COUNT(*) AS municipalities,
    COUNT(*) FILTER (WHERE NOT has_geometry) AS municipalities_without_geometry
FROM geo.mcvl_municipality_resolution_year
GROUP BY dataset
ORDER BY dataset;

SELECT
    dataset,
    mcvl_code,
    area_kind,
    label,
    member_municipality_count
FROM geo.mcvl_spatial_unit_year
ORDER BY dataset, area_kind, mcvl_code
LIMIT 50;
SQL
else
psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" \
  -v dataset="$DATASET" \
  -v code_source="$SQL_CODE_SOURCE" <<'SQL'
SELECT
    dataset,
    population_year,
    population_year_offset,
    area_kind,
    COUNT(*) AS spatial_units
FROM geo.mcvl_spatial_unit_year
WHERE dataset = :dataset
GROUP BY dataset, population_year, population_year_offset, area_kind
ORDER BY dataset, area_kind;

SELECT
    comparison_status,
    code_source,
    COUNT(*) AS codes,
    SUM(observed_rows) AS total_rows
FROM geo.validate_dataset_mcvl_codes(CAST(:dataset AS SMALLINT), :'code_source')
GROUP BY comparison_status, code_source
ORDER BY code_source, comparison_status;

SELECT
    code_source,
    mcvl_code,
    comparison_status,
    observed_rows,
    area_kind,
    label,
    province_code,
    has_geometry
FROM geo.validate_dataset_mcvl_codes(CAST(:dataset AS SMALLINT), :'code_source')
WHERE comparison_status <> 'expected_and_observed'
ORDER BY code_source, comparison_status, mcvl_code
LIMIT 100;
SQL
fi
