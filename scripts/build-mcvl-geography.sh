#!/bin/bash
set -euo pipefail

DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"
POPULATION_THRESHOLD="${1:-40000}"
POPULATION_YEAR_OFFSET="${2:-1}"

psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -c "SELECT geo.refresh_mcvl_spatial_units(${POPULATION_THRESHOLD}, ${POPULATION_YEAR_OFFSET});"

echo "MCVL-aware spatial units rebuilt with threshold ${POPULATION_THRESHOLD} and population-year offset ${POPULATION_YEAR_OFFSET}."
