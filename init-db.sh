#!/bin/bash
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    ALTER SYSTEM SET maintenance_work_mem TO '1GB';
    ALTER SYSTEM SET work_mem TO '256MB';
    ALTER SYSTEM SET commit_delay TO 0;
    
    -- Set wal_buffers, adjust the size according to your needs
    ALTER SYSTEM SET wal_buffers = '16MB';

    -- Set checkpoint_segments or max_wal_size depending on your PostgreSQL version
    -- For PostgreSQL 9.5 and earlier, use checkpoint_segments
    -- ALTER SYSTEM SET checkpoint_segments = 32;

    -- For PostgreSQL 9.6 and later, use max_wal_size
    ALTER SYSTEM SET max_wal_size = '1GB';

    -- Apply changes
    SELECT pg_reload_conf();
    
EOSQL

