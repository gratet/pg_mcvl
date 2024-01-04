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
FROM '/data/MCVL2020PERSONAL_CDF.TXT' WITH (FORMAT csv, DELIMITER ';');


-- Insert data into the main table after transformations
INSERT INTO person (ipf, birth_date, gender, nationality, birth_province, first_enrollment_province, habitual_residence, death_date, birth_country, education_level,dataset)
SELECT
    ipf,
    CASE 
        WHEN COALESCE(NULLIF(TRIM(birth_date), ''), '') = '' THEN NULL 
        ELSE TO_DATE(TRIM(birth_date) || '01', 'YYYYMMDD')
    END AS birth_date,
	gender,
    nationality,
    birth_province,
    first_enrollment_province,
    habitual_residence,
    CASE 
        WHEN COALESCE(NULLIF(TRIM(death_date), ''), '') = '' THEN NULL 
        ELSE TO_DATE(TRIM(death_date) || '01', 'YYYYMMDD')
    END AS death_date,
    birth_country,
    education_level,
    'MCVL2020'
FROM person_staging;

-- Clear the staging table
DROP TABLE person_staging;

COMMIT;
