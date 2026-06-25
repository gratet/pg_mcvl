
CREATE SCHEMA IF NOT EXISTS lookup;

--1
CREATE TABLE IF NOT EXISTS lookup.id_type (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 2
CREATE TABLE IF NOT EXISTS lookup.nationality (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 3
CREATE TABLE IF NOT EXISTS lookup.province (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 4
CREATE TABLE IF NOT EXISTS lookup.education_level (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 5
CREATE TABLE IF NOT EXISTS lookup.contribution_regime (
    key TEXT PRIMARY KEY,
    active TEXT, --B means obsolete
    label TEXT
);

-- 6
CREATE TABLE IF NOT EXISTS lookup.contribution_group (
    key TEXT PRIMARY KEY,
    active TEXT, --B means obsolete
    label TEXT
);

-- 7
CREATE TABLE IF NOT EXISTS lookup.contract_type (
    key TEXT PRIMARY KEY,
    active TEXT, --B means obsolete
    label TEXT
);

-- 8
CREATE TABLE IF NOT EXISTS lookup.end_enrrolment_cause_since_2013 (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 9
CREATE TABLE IF NOT EXISTS lookup.end_enrrolment_cause_2007_2012 (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 10
CREATE TABLE IF NOT EXISTS lookup.type_of_contractual_relationship (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 11
CREATE TABLE IF NOT EXISTS lookup.contribution_account_special_colective (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 12
-- Some source values encode the employer identifier type as either 0 or a letter.
-- Downstream joins should interpret those values according to the MCVL edition being loaded.
CREATE TABLE IF NOT EXISTS lookup.employer_id_type (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 13
CREATE TABLE IF NOT EXISTS lookup.employer_legal_type (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 14
CREATE TABLE IF NOT EXISTS lookup.relationship_other_entities (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 15
CREATE TABLE IF NOT EXISTS lookup.general_contribution_base_per_year (
    year TEXT PRIMARY KEY,
    minimum TEXT,
    maximum TEXT
);

-- 16
CREATE TABLE IF NOT EXISTS lookup.type_of_pension (
    key TEXT PRIMARY KEY,
    type TEXT,
    subtype TEXT,
    detail TEXT
);

-- 17
CREATE TABLE IF NOT EXISTS lookup.disability_degree (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 18
CREATE TABLE IF NOT EXISTS lookup.type_of_minimum (
    key TEXT PRIMARY KEY,
    label TEXT,
    description TEXT
);

-- 19
CREATE TABLE IF NOT EXISTS lookup.pension_regime (
    key TEXT PRIMARY KEY,
    label TEXT,
    comments TEXT
);

-- 20
CREATE TABLE IF NOT EXISTS lookup.pension_status (
    key TEXT PRIMARY KEY,
    label TEXT
);

-- 21
CREATE TABLE IF NOT EXISTS lookup.retirement_type (
    key TEXT PRIMARY KEY,
    label TEXT
);


-- /project folder is created in the docker compose file

COPY lookup.id_type FROM '/project/res/lookup/1_id_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.nationality FROM '/project/res/lookup/2_nationality.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.province FROM '/project/res/lookup/3_province.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.education_level FROM '/project/res/lookup/4_education_level.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.contribution_regime FROM '/project/res/lookup/5_contribution_regime.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.contribution_group FROM '/project/res/lookup/6_contribution_group.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.contract_type FROM '/project/res/lookup/7_contract_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.end_enrrolment_cause_since_2013 FROM '/project/res/lookup/8_end_enrrolment_cause_since_2013.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.end_enrrolment_cause_2007_2012 FROM '/project/res/lookup/9_end_enrrolment_cause_2007_2012.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.type_of_contractual_relationship FROM '/project/res/lookup/10_type_of_contractual_relationship.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.contribution_account_special_colective FROM '/project/res/lookup/11_contribution_account_special_colective.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.employer_id_type FROM '/project/res/lookup/12_employer_id_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.employer_legal_type FROM '/project/res/lookup/13_employer_legal_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.relationship_other_entities FROM '/project/res/lookup/14_relationship_other_entities.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.general_contribution_base_per_year FROM '/project/res/lookup/15_general_contribution_base_per_year.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.type_of_pension FROM '/project/res/lookup/16_type_of_pension.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.disability_degree FROM '/project/res/lookup/17_disability_degree.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.type_of_minimum FROM '/project/res/lookup/18_type_of_minimum.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.pension_regime FROM '/project/res/lookup/19_pension_regime.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.pension_status FROM '/project/res/lookup/20_pension_status.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY lookup.retirement_type FROM '/project/res/lookup/21_retirement_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);

