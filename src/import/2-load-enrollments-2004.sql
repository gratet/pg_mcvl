
BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.enrollment (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import

    ipf TEXT NOT NULL,
    contribution_regime TEXT,
    contribution_group TEXT,
    job_contract_type TEXT,
    part_time_coefficient NUMERIC(12, 2),
    real_date_start_enrollment DATE,
    real_date_end_enrollment DATE,
    end_enrollment_cause TEXT,
    disability_in_enrollment TEXT,
    
    ccc TEXT,
    cc_address TEXT,
    cc_activity_cnae2009 TEXT NULL, --2009-now
--    cc_activity_cnae1993 TEXT, --2004-2010
    cc_employees_number INTEGER,
    cc_first_employee_start_date DATE,
    cc_relationship_type TEXT,
    cc_special_collective TEXT,
    
    employer_id_type TEXT,
    employer_legal_type TEXT,
    paying_entity_id TEXT, --since 2005
    main_ccc TEXT,
    main_cc_province TEXT,
    first_contract_modification_date DATE, --since 2005
    first_contract_type TEXT, --since 2005
    first_part_time_coefficient NUMERIC(12, 2), --since 2005
    
    second_contract_modification_date DATE, --since 2005
    second_contract_type TEXT, --since 2005
    second_part_time_coefficient NUMERIC(12, 2), --since 2005
    
    initial_contribution_group_modification_date DATE, --since 2005
    initial_contribution_group TEXT, --since 2005
    
    cc_activity_cnae1993 TEXT, --2010-now

    farmers_special_contributing_system TEXT,--2013-2020
    relationship_with_other_entities TEXT,--2013-2020
    
    enrollment_register_date DATE,--2013-2020
    enrollment_leave_date DATE, --2013-2020
    
    colective_agreement_1 TEXT,
    colective_agreement_2 TEXT

);

-- Step 1: Create a temporary staging table for enrollment data
CREATE TABLE IF NOT EXISTS enrollment_staging (

    ipf TEXT NOT NULL,
    contribution_regime TEXT,
    contribution_group TEXT,
    job_contract_type TEXT,
    part_time_coefficient TEXT,
    real_date_start_enrollment TEXT,
    real_date_end_enrollment TEXT,
    end_enrollment_cause TEXT,
    disability_in_enrollment TEXT,
    
    ccc TEXT,
    cc_address TEXT,
--    cc_activity_cnae2009 TEXT NULL, --2009-now
    cc_activity_cnae1993 TEXT, --until 2009
    cc_employees_number INTEGER,
    cc_first_employee_start_date TEXT,
    cc_relationship_type TEXT,
    cc_special_collective TEXT,
    
    employer_id_type TEXT,
    employer_legal_type TEXT,
--    paying_entity_id TEXT, --2005-now, connect with tax_data
    
    main_ccc TEXT,
    main_cc_province TEXT,
    first_contract_modification_date TEXT, --2005-now
    first_contract_type TEXT, --2005-now
    first_part_time_coefficient TEXT, --2005-now
    
    second_contract_modification_date TEXT, --2005-now
    second_contract_type TEXT, --2005-now
    second_part_time_coefficient TEXT, --2005-now
    
    initial_contribution_group_modification_date TEXT, --2005-now
    initial_contribution_group TEXT --2005-now
    
--    cc_activity_cnae1993_new TEXT --until 2009
    
--    farmers_special_contributing_system TEXT,--2013-now
--    relationship_with_other_entities TEXT,--2013-now
    
--    enrollment_register_date TEXT,--2013-now
--    enrollment_leave_date TEXT --2013-now

--    colective_agreement_1 TEXT, --2021-now
--    colective_agreement_2 TEXT --2021-now
);

-- Step 2: Import data into the staging table
-- CHANGE FILE PATH!!!!!!
COPY enrollment_staging (
    ipf,
    contribution_regime,
    contribution_group,
    job_contract_type,
    part_time_coefficient,
    real_date_start_enrollment,
    real_date_end_enrollment,
    end_enrollment_cause,
    disability_in_enrollment,
    
    ccc,
    cc_address,
--    cc_activity_cnae2009,
    cc_activity_cnae1993,
    cc_employees_number,
    cc_first_employee_start_date,
    cc_relationship_type,
    cc_special_collective,
    
    employer_id_type,
    employer_legal_type,
--    paying_entity_id,
    
    main_ccc,
    main_cc_province,
    first_contract_modification_date,
    first_contract_type,
    first_part_time_coefficient,
    
    second_contract_modification_date,
    second_contract_type,
    second_part_time_coefficient,
    
    initial_contribution_group_modification_date,
    initial_contribution_group

--    cc_activity_cnae1993

--    farmers_special_contributing_system,
--    relationship_with_other_entities,
    
--    enrollment_register_date,
--    enrollment_leave_date
    
--    colective_agreement_1 TEXT, --2021-now
--    colective_agreement_2 TEXT --2021-now
)
FROM :file_path WITH (FORMAT csv, DELIMITER ';');

-- Step 3: Insert processed data into the main table
INSERT INTO mcvl:year.enrollment (
    
    dataset,
    
    ipf,
    contribution_regime,
    contribution_group,
    job_contract_type,
    part_time_coefficient,
    real_date_start_enrollment,
    real_date_end_enrollment,
    end_enrollment_cause,
    disability_in_enrollment,
    ccc,
    cc_address,
--    cc_activity_cnae2009,
    cc_activity_cnae1993,
    cc_employees_number,
    cc_first_employee_start_date,
    cc_relationship_type,
    cc_special_collective,
    employer_id_type,
    employer_legal_type,
--    paying_entity_id,
    
    main_ccc,
    main_cc_province,
    first_contract_modification_date,
    first_contract_type,
    first_part_time_coefficient,
    second_contract_modification_date,
    second_contract_type,
    second_part_time_coefficient,
    initial_contribution_group_modification_date,
    initial_contribution_group

--    cc_activity_cnae1993

--    farmers_special_contributing_system,
--    relationship_with_other_entities,
--    enrollment_register_date,
--    enrollment_leave_date
    
--    colective_agreement_1 TEXT, --2021-now
--    colective_agreement_2 TEXT --2021-now
    
)
SELECT

    :year, --dataset
    
    ipf,
    contribution_regime,
    contribution_group,
    job_contract_type,
    NULLIF(TRIM(part_time_coefficient), '')::NUMERIC(12, 2) AS part_time_coefficient,
    to_valid_date(real_date_start_enrollment) AS real_date_start_enrollment,
    to_valid_date(real_date_end_enrollment) AS real_date_end_enrollment,
    end_enrollment_cause,
    disability_in_enrollment,
    ccc,
    cc_address,
--    cc_activity_cnae2009,
    cc_activity_cnae1993,
    cc_employees_number,
    to_valid_date(cc_first_employee_start_date) AS cc_first_employee_start_date,
    cc_relationship_type,
    cc_special_collective,
    employer_id_type,
    employer_legal_type,
--    paying_entity_id,

    main_ccc,
    main_cc_province,
    to_valid_date(first_contract_modification_date) AS first_contract_modification_date,
    first_contract_type,
    NULLIF(TRIM(first_part_time_coefficient), '')::NUMERIC(12, 2) AS first_part_time_coefficient,
    to_valid_date(second_contract_modification_date) AS second_contract_modification_date,
    second_contract_type,
    NULLIF(TRIM(first_part_time_coefficient), '')::NUMERIC(12, 2) AS first_part_time_coefficient,
    to_valid_date(initial_contribution_group_modification_date) AS initial_contribution_group_modification_date,
    initial_contribution_group
    
--    cc_activity_cnae1993

--    farmers_special_contributing_system,
--    relationship_with_other_entities,
--    to_valid_date(enrollment_register_date) AS enrollment_register_date,
--    to_valid_date(enrollment_leave_date) AS enrollment_leave_date
        
--    colective_agreement_1 TEXT, --2021-now
--    colective_agreement_2 TEXT --2021-now
    
FROM enrollment_staging;

-- Step 4: Clean up the staging table
DROP TABLE enrollment_staging;

-- After loading data, attach the table as a partition to the main table
ALTER TABLE mcvl.enrollment ATTACH PARTITION mcvl:year.enrollment FOR VALUES IN (:year);

COMMIT;

