--DROP TABLE IF EXISTS enrollment;
CREATE TABLE IF NOT EXISTS enrollment (

    dataset INTEGER CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import

    ipf TEXT NOT NULL,
    contribution_regime TEXT,
    contribution_group TEXT,
    job_contract_type TEXT,
    part_time_coefficient NUMERIC,
    real_date_start_enrollment DATE,
    real_date_end_enrollment DATE,
    end_enrollment_cause TEXT,
    disability_in_enrollment TEXT,
    
    ccc TEXT,
    cc_address TEXT,
    cc_activity_cnae2009 TEXT NULL, --2009-now
    cc_activity_cnae1993_old TEXT, --until 2009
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
    first_part_time_coefficient NUMERIC, --since 2005
    
    second_contract_modification_date DATE, --since 2005
    second_contract_type TEXT, --since 2005
    second_part_time_coefficient NUMERIC, --since 2005
    
    initial_contribution_group_modification_date DATE, --since 2005
    initial_contribution_group TEXT, --since 2005
    
    cc_activity_cnae1993_new TEXT, --2010-now

    farmers_special_contributing_system TEXT,--2013-2020
    relationship_with_other_entities TEXT,--2013-2020
    
    enrollment_register_date DATE,--2013-2020
    enrollment_leave_date DATE, --2013-2020
    
    colective_agreement_1 TEXT,
    colective_agreement_2 TEXT

);

