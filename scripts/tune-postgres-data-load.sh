#!/bin/bash
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    ALTER SYSTEM SET maintenance_work_mem TO '1GB';
    ALTER SYSTEM SET work_mem TO '256MB';
    ALTER SYSTEM SET commit_delay TO 0;

    ALTER SYSTEM SET wal_buffers = '16MB';

    ALTER SYSTEM SET max_wal_size = '1GB';

    SELECT pg_reload_conf();
EOSQL

