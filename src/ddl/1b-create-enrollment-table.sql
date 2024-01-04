CREATE TABLE IF NOT EXISTS enrollment (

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
    cc_activity_cnae2009 TEXT NULL, --since 2009
    cc_employees_number INTEGER,
    cc_first_employee_start_date DATE,
    cc_relationship_type TEXT,
    cc_special_collective TEXT,
    
    employer_id_type TEXT,
    employer_legal_type TEXT,
    paying_entity_id TEXT,
    main_ccc TEXT,
    main_cc_province TEXT,
    first_contract_modification_date DATE NULL, --since 2005
    first_contract_type TEXT NULL, --since 2005
    first_part_time_coefficient NUMERIC NULL, --since 2005
    
    second_contract_modification_date DATE NULL, --since 2005
    second_contract_type TEXT NULL, --since 2005
    second_part_time_coefficient NUMERIC NULL, --since 2005
    
    initial_contribution_group_modification_date DATE NULL, --since 2005
    initial_contribution_group TEXT NULL, --since 2005
    cc_activity_cnae1993 TEXT NULL, --until 2009
    farmers_special_contributing_system TEXT NULL,--2013-2020
    relationship_with_other_entities TEXT NULL,--2013-2020
    
    enrollment_register_date DATE NULL,--2013-2020
    enrollment_leave_date DATE NULL,--2013-2020
    
    dataset TEXT NOT NULL, --Meta MCVL

    CONSTRAINT fk_person FOREIGN KEY (ipf, dataset) REFERENCES person(ipf, dataset)
);

