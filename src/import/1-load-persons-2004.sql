BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.person (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import
    
    ipf 			TEXT NOT NULL,
    birth_date 			DATE,
    gender			TEXT,
    nationality 		TEXT,
    birth_province 		TEXT,
    first_enrollment_province 	TEXT,
    habitual_residence 		TEXT,
    death_date 			DATE
--    birth_country 		TEXT, --2005-2022
--    education_level 		TEXT --2005-2022
);

CREATE TEMP TABLE IF NOT EXISTS person_staging (
    ipf TEXT NOT NULL,
    birth_date TEXT,
    gender TEXT,
    nationality TEXT,
    birth_province TEXT,
    first_enrollment_province TEXT,
    habitual_residence TEXT,
    death_date TEXT
--    birth_country TEXT,--2005-2022
--    education_level TEXT--2005-2022
);

COPY person_staging (
    ipf, 
    birth_date, 
    gender, 
    nationality, 
    birth_province, 
    first_enrollment_province, 
    habitual_residence, 
    death_date
--    birth_country, --2005-2022
--    education_level --2005-2022
) FROM :file_path WITH (FORMAT csv, DELIMITER ';');

INSERT INTO mcvl:year.person (
    dataset, 
    ipf, 
    birth_date, 
    gender, 
    nationality, 
    birth_province, 
    first_enrollment_province, 
    habitual_residence, 
    death_date
--    birth_country, --2005-2022
--    education_level --2005-2022
)
SELECT
    :year,
    ipf,
    to_valid_date(birth_date) AS birth_date,
    gender,
    nationality,
    birth_province,
    first_enrollment_province,
    habitual_residence,
    to_valid_date(death_date) AS death_date
--    birth_country, --2005-2022
--    education_level --2005-2022
FROM person_staging;

DROP TABLE person_staging;

-- After loading data, attach the table as a partition to the main table
ALTER TABLE mcvl.person ATTACH PARTITION mcvl:year.person FOR VALUES IN (:year);

COMMIT;

