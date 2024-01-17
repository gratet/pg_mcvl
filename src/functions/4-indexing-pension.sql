/*
Function Name: update_indexes_for_pension
Purpose: 
    Drops and recreates an index on the 'ipf' field of the 'pension' table in different schemas to ensure it is updated.

Parameters:
    schema_name - TEXT: The name of the schema where the 'pension' table is located.

Usage:
    -- To update indexes on the 'pension' table in the 'mcvl2020' schema:
    SELECT update_indexes_for_pension('mcvl2020');

    -- To update indexes on the 'pension' table in another schema, e.g., 'schema2':
    SELECT update_indexes_for_pension('schema2');

Notes:
    - The function operates within a transaction to ensure that all index operations are completed successfully.
    - Review the index and its impact on performance, especially in large databases.
*/

CREATE OR REPLACE FUNCTION mcvl.update_indexes_for_pension(schema_name TEXT) RETURNS VOID AS $$
DECLARE 
    year SMALLINT;
BEGIN
    year := SUBSTRING(schema_name FROM 5);

    -- Drop existing index if it exists and recreate it
    -- Index for the 'ipf' field

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_pension_ipf;';
    EXECUTE 'CREATE INDEX idx_pension_ipf ON ' || schema_name || '.pension (ipf);';

    -- Analyze the table
    EXECUTE 'ANALYZE ' || schema_name || '.pension;';
    
    -- After indexing the data, attach the table as a partition to the main table
    EXECUTE 'ALTER TABLE mcvl.pension ATTACH PARTITION ' || schema_name || '.pension FOR VALUES IN (' || year || ');';

EXCEPTION
    WHEN OTHERS THEN
        -- Rollback the transaction in case of an error
        RAISE;
END;
$$ LANGUAGE plpgsql;
