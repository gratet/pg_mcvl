/*
Function Name: check_duplicate_person
Purpose: 
    This function is designed to identify duplicate records in the 'person' table across different schemas, 
    specifically focusing on duplicates in the 'ipf' column. 
    It is particularly useful for checking duplicates before adding a primary key to the 'ipf' column. 
    The function returns a list of potential duplicate entries based on the 'ipf'.

Parameters:
    schema_name - TEXT: The name of the schema where the 'person' table is located.

Returns:
    A table with the following columns:
    - ipf (TEXT)
    - duplicate_count (INTEGER): The count of duplicate records.

Usage:
    -- To check for duplicates in the 'person' table of the 'mcvl2020' schema:
    SELECT * FROM check_duplicate_person('mcvl2020');

    -- To check for duplicates in the 'person' table of another schema, e.g., 'schema2':
    SELECT * FROM check_duplicate_person('schema2');

Notes:
    - Ensure that the function has the necessary permissions to access the specified schemas and tables.
    - The function dynamically constructs and executes a SQL query based on the provided schema name.
    - Handle the results with care, especially if using this function as a basis for data modification or deletion.
*/

CREATE OR REPLACE FUNCTION check_duplicate_person(schema_name TEXT)
RETURNS TABLE(
    ipf TEXT,
    duplicate_count BIGINT
) AS $$
DECLARE
    query TEXT;
BEGIN
    query := 'SELECT
                ipf,
                COUNT(*) as duplicate_count
              FROM ' || schema_name || '.person
              GROUP BY ipf
              HAVING COUNT(*) > 1
              ORDER BY duplicate_count DESC, ipf';

    RETURN QUERY EXECUTE query;
END;
$$ LANGUAGE plpgsql;

