/*
Function Name: update_indexes_for_person
Purpose: 
    Drops and recreates various indexes (both unique and non-unique, single column and composite) 
    on the 'person' table in different schemas to ensure they are updated.

Parameters:
    schema_name - TEXT: The name of the schema where the 'person' table is located.

Usage:
    -- To update indexes on the 'person' table in the 'mcvl2020' schema:
    SELECT update_indexes_for_person('mcvl2020');

    -- To update indexes on the 'person' table in another schema, e.g., 'schema2':
    SELECT update_indexes_for_person('schema2');

Notes:
    - The function operates within a transaction to ensure that all index operations are completed successfully.
    - Review the indexes and their impact on performance, especially in large databases.
*/

CREATE OR REPLACE FUNCTION mcvl.update_indexes_for_person(schema_name TEXT) RETURNS VOID AS $$
DECLARE 
    year SMALLINT;
BEGIN
    year := SUBSTRING(schema_name FROM 5);
    
    -- Drop existing indexes if they exist and recreate them
    -- Unique Index
--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_ipf;';
--    EXECUTE 'CREATE UNIQUE INDEX idx_person_ipf ON ' || schema_name || '.person (ipf);'; -- THINK ABOUT DUPLICATED IPFs "Pensionistas de orfandad"

    -- Single Column Indexes
--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_dataset;';
--    EXECUTE 'CREATE INDEX idx_person_dataset ON ' || schema_name || '.person (dataset);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_birth_date;';
    EXECUTE 'CREATE INDEX idx_person_birth_date ON ' || schema_name || '.person (birth_date);';

--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_gender;';
--    EXECUTE 'CREATE INDEX idx_person_gender ON ' || schema_name || '.person (gender);';

--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_nationality;';
--    EXECUTE 'CREATE INDEX idx_person_nationality ON ' || schema_name || '.person (nationality);';

--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_birth_province;';
--    EXECUTE 'CREATE INDEX idx_person_birth_province ON ' || schema_name || '.person (birth_province);';

--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_first_enrollment_province;';
--    EXECUTE 'CREATE INDEX idx_person_first_enrollment_province ON ' || schema_name || '.person (first_enrollment_province);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_habitual_residence;';
    EXECUTE 'CREATE INDEX idx_person_habitual_residence ON ' || schema_name || '.person (habitual_residence);';

    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_death_date;';
    EXECUTE 'CREATE INDEX idx_person_death_date ON ' || schema_name || '.person (death_date);';

--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_birth_country;';
--    EXECUTE 'CREATE INDEX idx_person_birth_country ON ' || schema_name || '.person (birth_country);';

--    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_education_level;';
--    EXECUTE 'CREATE INDEX idx_person_education_level ON ' || schema_name || '.person (education_level);';

    -- Composite Indexes
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_birth_habitual;';
    EXECUTE 'CREATE INDEX idx_person_birth_habitual ON ' || schema_name || '.person (birth_date, habitual_residence);';
    
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_death_habitual;';
    EXECUTE 'CREATE INDEX idx_person_death_habitual ON ' || schema_name || '.person (death_date, habitual_residence);';
    
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_birth_death;';
    EXECUTE 'CREATE INDEX idx_person_birth_death ON ' || schema_name || '.person (birth_date, death_date);';
    
    EXECUTE 'DROP INDEX IF EXISTS ' || schema_name || '.idx_person_birth_death_habitual;';
    EXECUTE 'CREATE INDEX idx_person_birth_death_habitual ON ' || schema_name || '.person (birth_date, death_date, habitual_residence);';

    -- Analyze the table
    EXECUTE 'ANALYZE ' || schema_name || '.person;';
    
    -- After indexing the data, attach the table as a partition to the main table
    EXECUTE 'ALTER TABLE mcvl.person ATTACH PARTITION ' || schema_name || '.person FOR VALUES IN (' || year || ');';

EXCEPTION
    WHEN OTHERS THEN
        -- Rollback the transaction in case of an error
        RAISE;
END;
$$ LANGUAGE plpgsql;
