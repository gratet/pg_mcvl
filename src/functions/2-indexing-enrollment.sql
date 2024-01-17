/*
Function Name: update_indexes_for_enrollment
Purpose: 
    Drops and recreates various indexes (both single column and composite) 
    on the 'enrollment' table in different schemas to ensure they are updated.
    Focuses on the columns real_date_start_enrollment, real_date_end_enrollment, and cc_address.

Parameters:
    schema_name - TEXT: The name of the schema where the 'enrollment' table is located.

Usage:
    -- To update indexes on the 'enrollment' table in the 'mcvl2020' schema:
    SELECT update_indexes_for_enrollment('mcvl2020');

    -- To update indexes on the 'enrollment' table in another schema, e.g., 'schema2':
    SELECT update_indexes_for_enrollment('schema2');

Notes:
    - The function operates within a transaction to ensure that all index operations are completed successfully.
    - Review the indexes and their impact on performance, especially in large databases.
*/

CREATE OR REPLACE FUNCTION mcvl.update_indexes_for_enrollment(schema_name TEXT) RETURNS VOID AS $$
DECLARE 
    year SMALLINT;
BEGIN
    year := SUBSTRING(schema_name FROM 5);

    -- Single Column Indexes
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_enrollment_ipf;';
    EXECUTE 'CREATE INDEX idx_enrollment_ipf ON ' || schema_name || '.enrollment (ipf);';
    
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_enrollment_cc_address;';
    EXECUTE 'CREATE INDEX idx_enrollment_cc_address ON ' || schema_name || '.enrollment (cc_address);';

-- Composite Indexes
    
    -- Composite Indexes on date fields and cc_address
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_enrollment_start_end;';
    EXECUTE 'CREATE INDEX idx_enrollment_start_end ON ' || schema_name || '.enrollment (real_date_start_enrollment, real_date_end_enrollment);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_enrollment_start_cc;';
    EXECUTE 'CREATE INDEX idx_enrollment_start_cc ON ' || schema_name || '.enrollment (real_date_start_enrollment, cc_address);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_enrollment_end_cc;';
    EXECUTE 'CREATE INDEX idx_enrollment_end_cc ON ' || schema_name || '.enrollment (real_date_end_enrollment, cc_address);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_enrollment_start_end_cc;';
    EXECUTE 'CREATE INDEX idx_enrollment_start_end_cc ON ' || schema_name || '.enrollment (real_date_start_enrollment, real_date_end_enrollment, cc_address);';

    -- Analyze the table
    EXECUTE 'ANALYZE ' || schema_name || '.enrollment;';
    
    -- After indexing the data, attach the table as a partition to the main table
    EXECUTE 'ALTER TABLE mcvl.enrollment ATTACH PARTITION ' || schema_name || '.enrollment FOR VALUES IN (' || year || ');';

EXCEPTION
    WHEN OTHERS THEN

        RAISE;
END;
$$ LANGUAGE plpgsql;
