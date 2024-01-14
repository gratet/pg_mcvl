/*
Function Name: update_indexes_for_tax_data
Purpose: 
    Drops and recreates an index on the 'ipf' field of the 'tax_data' table in different schemas to ensure it is updated.

Parameters:
    schema_name - TEXT: The name of the schema where the 'tax_data' table is located.

Usage:
    -- To update indexes on the 'tax_data' table in the 'mcvl2020' schema:
    SELECT update_indexes_for_tax_data('mcvl2020');

    -- To update indexes on the 'tax_data' table in another schema, e.g., 'schema2':
    SELECT update_indexes_for_tax_data('schema2');

Notes:
    - The function operates within a transaction to ensure that all index operations are completed successfully.
    - Review the index and its impact on performance, especially in large databases.
*/

CREATE OR REPLACE FUNCTION update_indexes_for_tax_data(schema_name TEXT) RETURNS VOID AS $$
BEGIN

    -- Drop existing index if it exists and recreate it
    -- Index for the 'ipf' field

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_tax_data_ipf;';
    EXECUTE 'CREATE INDEX idx_tax_data_ipf ON ' || schema_name || '.tax_data (ipf);';

    -- Analyze the table
    EXECUTE 'ANALYZE ' || schema_name || '.tax_data;';

EXCEPTION
    WHEN OTHERS THEN
        -- Rollback the transaction in case of an error
        RAISE;
END;
$$ LANGUAGE plpgsql;
