
CREATE SCHEMA IF NOT EXISTS mcvl;

CREATE TABLE IF NOT EXISTS mcvl.cohabitating (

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

) PARTITION BY LIST (dataset);

