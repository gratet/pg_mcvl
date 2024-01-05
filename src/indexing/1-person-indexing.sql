-- Indexes for the 'person' table

-- CREATE UNIQUE INDEX idx_person_ipf ON person (ipf);

-- Single column indexes

-- CREATE INDEX idx_person_birth_date ON person (birth_date);
-- CREATE INDEX idx_person_gender ON person (gender);
-- CREATE INDEX idx_person_nationality ON person (nationality);
-- CREATE INDEX idx_person_birth_province ON person (birth_province);
-- CREATE INDEX idx_person_first_enrollment_province ON person (first_enrollment_province);
-- CREATE INDEX idx_person_habitual_residence ON person (habitual_residence);
-- CREATE INDEX idx_person_death_date ON person (death_date);
-- CREATE INDEX idx_person_birth_country ON person (birth_country);
-- CREATE INDEX idx_person_education_level ON person (education_level);
-- CREATE INDEX idx_person_dataset ON person (dataset);

-- Composite indexes

-- CREATE INDEX idx_person_birth_country_education ON person (birth_country, education_level);
-- CREATE INDEX idx_person_nationality_birth_province ON person (nationality, birth_province);

ANALYZE person;
