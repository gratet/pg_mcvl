
CREATE SCHEMA IF NOT EXISTS mcvl;

CREATE TABLE IF NOT EXISTS mcvl.person (
    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import
    
    ipf TEXT NOT NULL,
    birth_date DATE,
    gender TEXT,
    nationality TEXT,
    birth_province TEXT,
    first_enrollment_province TEXT,
    habitual_residence TEXT,
    death_date DATE,
    
    birth_country TEXT NULL, -- since 2004
    education_level TEXT NULL --since 2004

) PARTITION BY LIST (dataset);
