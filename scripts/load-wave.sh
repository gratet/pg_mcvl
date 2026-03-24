#!/bin/bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: bash /project/scripts/load-wave.sh <year> [table ...]"
  echo "Example: bash /project/scripts/load-wave.sh 2021"
  exit 1
fi

YEAR="$1"
shift

if [ "$#" -gt 0 ]; then
  tables=("$@")
else
  tables=(
    person
    enrollment
    contribution_1_9
    contribution_10_12
    contribution_13
    pension
    cohabitating
    tax_data
  )
fi

for table in "${tables[@]}"; do
  echo "Loading ${table} for ${YEAR}"
  /project/src/import/load-data.sh --dataset "$YEAR" --datatable "$table"
done

echo "Finished loading requested tables for ${YEAR}."
