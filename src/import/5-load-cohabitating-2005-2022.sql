BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.cohabitating (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted during bulk import

    ipf TEXT,
    birth_date_1 DATE, -- from aaaa/mm
    gender_1 TEXT, --1 varón, 2 mujer
    birth_date_2 DATE,
    gender_2 TEXT,
    birth_date_3 DATE,
    gender_3 TEXT,
    birth_date_4 DATE,
    gender_4 TEXT,
    birth_date_5 DATE,
    gender_5 TEXT,
    birth_date_6 DATE,
    gender_6 TEXT,
    birth_date_7 DATE,
    gender_7 TEXT,
    birth_date_8 DATE,
    gender_8 TEXT,
    birth_date_9 DATE,
    gender_9 TEXT,
    birth_date_10 DATE,
    gender_10 TEXT
    
);

CREATE TEMP TABLE IF NOT EXISTS cohabitating_staging (
    ipf TEXT,
    birth_date_1 TEXT, -- from aaaa/mm
    gender_1 TEXT, --1 varón, 2 mujer
    birth_date_2 TEXT,
    gender_2 TEXT,
    birth_date_3 TEXT,
    gender_3 TEXT,
    birth_date_4 TEXT,
    gender_4 TEXT,
    birth_date_5 TEXT,
    gender_5 TEXT,
    birth_date_6 TEXT,
    gender_6 TEXT,
    birth_date_7 TEXT,
    gender_7 TEXT,
    birth_date_8 TEXT,
    gender_8 TEXT,
    birth_date_9 TEXT,
    gender_9 TEXT,
    birth_date_10 TEXT,
    gender_10 TEXT
);




COPY cohabitating_staging (ipf, birth_date_1, gender_1, birth_date_2, gender_2, birth_date_3, gender_3, birth_date_4, gender_4, birth_date_5, gender_5, birth_date_6, gender_6, birth_date_7, gender_7, birth_date_8, gender_8, birth_date_9, gender_9, birth_date_10, gender_10)
FROM :file_path WITH (FORMAT csv, DELIMITER ';');

INSERT INTO mcvl:year.cohabitating (dataset, ipf, birth_date_1, gender_1, birth_date_2, gender_2, birth_date_3, gender_3, birth_date_4, gender_4, birth_date_5, gender_5, birth_date_6, gender_6, birth_date_7, gender_7, birth_date_8, gender_8, birth_date_9, gender_9, birth_date_10, gender_10)
SELECT
    :year,
    ipf,
    to_valid_date(birth_date_1) AS birth_date_1,
    gender_1, --1 varón, 2 mujer
    to_valid_date(birth_date_2) AS birth_date_2,
    gender_2,
    to_valid_date(birth_date_3) AS birth_date_3,
    gender_3,
    to_valid_date(birth_date_4) AS birth_date_4,
    gender_4,
    to_valid_date(birth_date_5) AS birth_date_5,
    gender_5,
    to_valid_date(birth_date_6) AS birth_date_6,
    gender_6,
    to_valid_date(birth_date_7) AS birth_date_7,
    gender_7,
    to_valid_date(birth_date_8) AS birth_date_8,
    gender_8,
    to_valid_date(birth_date_9) AS birth_date_9,
    gender_9,
    to_valid_date(birth_date_10) AS birth_date_10,
    gender_10
FROM cohabitating_staging;

DROP TABLE cohabitating_staging;

-- After loading data, attach the table as a partition to the main table
ALTER TABLE mcvl.cohabitating ATTACH PARTITION mcvl:year.cohabitating FOR VALUES IN (:year);

COMMIT;

