--1
CREATE TABLE IF NOT EXISTS id_type (
    key TEXT,
    label TEXT
);

-- 2
CREATE TABLE IF NOT EXISTS nationality (
    key TEXT,
    label TEXT
);

-- 3
CREATE TABLE IF NOT EXISTS province (
    key TEXT,
    label TEXT
);

-- 4
CREATE TABLE IF NOT EXISTS education_level (
    key TEXT,
    label TEXT
);

-- 5
CREATE TABLE IF NOT EXISTS contribution_regime (
    key TEXT,
    active TEXT, --B means obsolete
    label TEXT
);

-- 6
CREATE TABLE IF NOT EXISTS contribution_group (
    key TEXT,
    active TEXT, --B means obsolete
    label TEXT
);

-- 7
CREATE TABLE IF NOT EXISTS contract_type (
    key TEXT,
    active TEXT, --B means obsolete
    label TEXT
);

-- 8
CREATE TABLE IF NOT EXISTS end_enrrolment_cause_since_2013 (
    key TEXT,
    label TEXT
);

-- 9
CREATE TABLE IF NOT EXISTS end_enrrolment_cause_2007_2012 (
    key TEXT,
    label TEXT
);

-- 10
CREATE TABLE IF NOT EXISTS type_of_contractual_relationship (
    key TEXT,
    label TEXT
);

-- 11
CREATE TABLE IF NOT EXISTS contribution_account_special_colective (
    key TEXT,
    label TEXT
);

-- 12
-- TODO: Hay una categoria "0 o letra" que se deberia interpretar en el Join.
CREATE TABLE IF NOT EXISTS employer_id_type (
    key TEXT,
    label TEXT
);

-- 13
CREATE TABLE IF NOT EXISTS employer_legal_type (
    key TEXT,
    label TEXT
);

-- 14
CREATE TABLE IF NOT EXISTS relationship_other_entities (
    key TEXT,
    label TEXT
);

-- 15
CREATE TABLE IF NOT EXISTS general_contribution_base_per_year (
    year TEXT,
    minimum TEXT,
    maximum TEXT
);

-- 16
CREATE TABLE IF NOT EXISTS type_of_pension (
    key TEXT,
    type TEXT,
    subtype TEXT,
    detail TEXT
);

-- 17
CREATE TABLE IF NOT EXISTS disability_degree (
    key TEXT,
    label TEXT
);

-- 18
CREATE TABLE IF NOT EXISTS type_of_minimum (
    key TEXT,
    label TEXT,
    description TEXT
);

-- 19
CREATE TABLE IF NOT EXISTS pension_regime (
    key TEXT,
    label TEXT,
    comments TEXT
);

-- 20
CREATE TABLE IF NOT EXISTS pension_status (
    key TEXT,
    label TEXT
);

-- 21
CREATE TABLE IF NOT EXISTS retirement_type (
    key TEXT,
    label TEXT
);

