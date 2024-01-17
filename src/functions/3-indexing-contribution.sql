/*
Function Name: update_indexes_for_contribution
Purpose: 
    Drops and recreates various indexes (both unique and non-unique, single column and composite) 
    on the 'contribution' table in different schemas to ensure they are updated, focusing on 'ipf' and 'year' fields.

Parameters:
    schema_name - TEXT: The name of the schema where the 'contribution' table is located.

Usage:
    -- To update indexes on the 'contribution' table in the 'mcvl2020' schema:
    SELECT update_indexes_for_contribution('mcvl2020');

    -- To update indexes on the 'contribution' table in another schema, e.g., 'schema2':
    SELECT update_indexes_for_contribution('schema2');

Notes:
    - The function operates within a transaction to ensure that all index operations are completed successfully.
    - Review the indexes and their impact on performance, especially in large databases.
*/

CREATE OR REPLACE FUNCTION mcvl.update_indexes_for_contribution(schema_name TEXT) RETURNS VOID AS $$
DECLARE 
    year SMALLINT;
BEGIN
    year := SUBSTRING(schema_name FROM 5);

    -- Drop existing indexes if they exist and recreate them
    -- Indexes for the 'ipf' and 'year' fields

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_contribution_ipf;';
    EXECUTE 'CREATE INDEX idx_contribution_ipf ON ' || schema_name || '.contribution (ipf);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_contribution_year;';
    EXECUTE 'CREATE INDEX idx_contribution_year ON ' || schema_name || '.contribution (year);';

    -- Composite Index
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_contribution_ipf_year;';
    EXECUTE 'CREATE INDEX idx_contribution_ipf_year ON ' || schema_name || '.contribution (ipf, year);';

    -- Analyze the table
    EXECUTE 'ANALYZE ' || schema_name || '.contribution;';
    
    -- After indexing the data, attach the table as a partition to the main table
    EXECUTE 'ALTER TABLE mcvl.contribution ATTACH PARTITION ' || schema_name || '.contribution FOR VALUES IN (' || year || ');';

EXCEPTION
    WHEN OTHERS THEN
        -- Rollback the transaction in case of an error
        RAISE;
END;
$$ LANGUAGE plpgsql;
