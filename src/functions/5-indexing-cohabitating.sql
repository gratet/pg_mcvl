/*
Function Name: update_indexes_for_cohabitating
Purpose: 
    Drops and recreates an index on the 'ipf' field of the 'cohabitating' table in different schemas to ensure it is updated.

Parameters:
    schema_name - TEXT: The name of the schema where the 'cohabitating' table is located.

Usage:
    -- To update indexes on the 'cohabitating' table in the 'mcvl2020' schema:
    SELECT update_indexes_for_cohabitating('mcvl2020');

    -- To update indexes on the 'cohabitating' table in another schema, e.g., 'schema2':
    SELECT update_indexes_for_cohabitating('schema2');

Notes:
    - The function operates within a transaction to ensure that all index operations are completed successfully.
    - Review the index and its impact on performance, especially in large databases.
*/

CREATE OR REPLACE FUNCTION mcvl.update_indexes_for_cohabitating(schema_name TEXT) RETURNS VOID AS $$
DECLARE 
    year SMALLINT;
BEGIN
    year := SUBSTRING(schema_name FROM 5);

    -- Drop existing index if it exists and recreate it
    -- Index for the 'ipf' field

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_cohabitating_ipf;';
    EXECUTE 'CREATE INDEX idx_cohabitating_ipf ON ' || schema_name || '.cohabitating (ipf);';

    -- Analyze the table
    EXECUTE 'ANALYZE ' || schema_name || '.cohabitating;';
    
    -- After indexing the data, attach the table as a partition to the main table
    EXECUTE 'ALTER TABLE mcvl.cohabitating ATTACH PARTITION ' || schema_name || '.cohabitating FOR VALUES IN (' || year || ');';

EXCEPTION
    WHEN OTHERS THEN
        -- Rollback the transaction in case of an error
        RAISE;
END;
$$ LANGUAGE plpgsql;
