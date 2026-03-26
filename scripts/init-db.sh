#!/bin/bash
set -euo pipefail

DB_NAME="${POSTGRES_DB:-mcvl}"
DB_USER="${POSTGRES_USER:-user}"

sql_files=(
  /project/src/ddl/0-lookup-tables.sql
  /project/src/ddl/1-person-master.sql
  /project/src/ddl/2-enrollment-master.sql
  /project/src/ddl/3-contribution-master.sql
  /project/src/ddl/4-pension-master.sql
  /project/src/ddl/5-cohabitating-master.sql
  /project/src/ddl/6-tax_data-master.sql
  /project/src/ddl/7-geo-schema.sql
  /project/src/functions/to_valid_date.sql
  /project/src/functions/1-indexing_person.sql
  /project/src/functions/2-indexing-enrollment.sql
  /project/src/functions/3-indexing-contribution.sql
  /project/src/functions/4-indexing-pension.sql
  /project/src/functions/5-indexing-cohabitating.sql
  /project/src/functions/6-indexing-tax_data.sql
  /project/src/functions/7-geo-functions.sql
)

for sql_file in "${sql_files[@]}"; do
  echo "Running ${sql_file}"
  psql -v ON_ERROR_STOP=1 -U "$DB_USER" -d "$DB_NAME" -f "$sql_file"
done

echo "Database schema and helper functions initialized."
