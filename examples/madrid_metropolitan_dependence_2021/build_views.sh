#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

docker compose --project-directory "$ROOT_DIR" exec -T postgis psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" \
  -f /project/examples/madrid_metropolitan_dependence_2021/sql/madrid_city_employment_residence_2021.sql \
  -f /project/examples/madrid_metropolitan_dependence_2021/sql/madrid_population_reference_2022.sql

echo "Madrid example materialized views rebuilt."
