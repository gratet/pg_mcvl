BEGIN;

-- Step 1: Create a backup table
CREATE TABLE IF NOT EXISTS contribution_backup (
    ipf TEXT,
    ccc TEXT,
    year INTEGER,
    jan REAL,
    feb REAL,
    mar REAL,
    apr REAL,
    may REAL,
    jun REAL,
    jul REAL,
    aug REAL,
    sep REAL,
    oct REAL,
    nov REAL,
    dec REAL,
    total REAL
);

-- Step 2: Import data into contribution_backup
-- Ensure to modify the file path and repeat this step for all your CSV files
COPY contribution_backup (ipf, ccc, year, jan, feb, mar, apr, may, jun, jul, aug, sep, oct, nov, dec, total)
FROM '/path/to/contribution_file.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);

-- Step 3: Insert and transform data into the final table
INSERT INTO contribution (
    ipf, ccc, year, jan, feb, mar, apr, may, jun, jul, aug, sep, oct, nov, dec, total
)
SELECT
    ipf,
    ccc,
    year,
    jan / 100,
    feb / 100,
    mar / 100,
    apr / 100,
    may / 100,
    jun / 100,
    jul / 100,
    aug / 100,
    sep / 100,
    oct / 100,
    nov / 100,
    dec / 100,
    total / 100
FROM
    contribution_backup;

-- Step 4: Clean up
DROP TABLE IF EXISTS contribution_backup;

COMMIT;

