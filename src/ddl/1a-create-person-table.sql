--DROP TABLE IF EXISTS person;
CREATE TABLE IF NOT EXISTS person (
    ipf TEXT NOT NULL,
    birth_date DATE,
    gender TEXT,
    nationality TEXT,
    birth_province TEXT,
    first_enrollment_province TEXT,
    habitual_residence TEXT,
    death_date DATE,
    birth_country TEXT NULL,
    education_level TEXT NULL,
    dataset TEXT NOT NULL --Meta MCVL
);
