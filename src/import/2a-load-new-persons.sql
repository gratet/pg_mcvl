--ROLLBACK;

BEGIN;

-- Create a temporary or staging table
CREATE TEMP TABLE IF NOT EXISTS person_staging (
    ipf TEXT NOT NULL,
    birth_date TEXT,
    gender TEXT,
    nationality TEXT,
    birth_province TEXT,
    first_enrollment_province TEXT,
    habitual_residence TEXT,
    death_date TEXT,
    birth_country TEXT,
    education_level TEXT
);

-- Import data into the staging table
-- CHANGE FILE PATH!!!!!!
-- Linking data through docker volume
COPY person_staging (ipf, birth_date, gender, nationality, birth_province, first_enrollment_province, habitual_residence, death_date, birth_country, education_level)
FROM '/data/mcvl/MCVL2020PERSONAL_CDF.TXT' WITH (FORMAT csv, DELIMITER ';');


-- Insert data into the main table after transformations
INSERT INTO person (dataset, ipf, birth_date, gender, nationality, birth_province, first_enrollment_province, habitual_residence, death_date, birth_country, education_level)
SELECT
    2020, -- the year of the dataset being imported
    ipf,
    to_valid_date(birth_date) AS birth_date,
    gender,
    nationality,
    birth_province,
    first_enrollment_province,
    habitual_residence,
    to_valid_date(death_date) AS death_date,
    
    birth_country,
    education_level
FROM person_staging;

-- Clear the staging table
DROP TABLE person_staging;

COMMIT;
