#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

docker compose --project-directory "$ROOT_DIR" exec -T postgis psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" \
  -f /project/examples/seville_labour_profile_2021/sql/seville_labour_profile_2021.sql \
  -f /project/examples/seville_labour_profile_2021/sql/seville_labour_profile_2021_diagnostics.sql

echo "Seville labour-profile materialized views rebuilt."
