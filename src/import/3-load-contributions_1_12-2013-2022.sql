BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.contribution (

    --Meta MCVL, inserted in bulk import
    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL,
    
    ipf TEXT NOT NULL,
    ccc TEXT NOT NULL,
    
    real_date_start_enrollment DATE, --2004-2012
    enrollment_register_date DATE,--2004-2012
    real_date_end_enrollment DATE,--2004-2012
    enrollment_leave_date DATE,--2004-2012
    
    contribution_group TEXT, --2004-2012
    
    year SMALLINT,

    jan NUMERIC(12, 2),
    jan_pro NUMERIC(12, 2),--2004
    feb NUMERIC(12, 2),
    feb_pro NUMERIC(12, 2),--2004
    mar NUMERIC(12, 2),
    mar_pro NUMERIC(12, 2),--2004
    apr NUMERIC(12, 2),
    apr_pro NUMERIC(12, 2),--2004
    may NUMERIC(12, 2),
    may_pro NUMERIC(12, 2),--2004
    jun NUMERIC(12, 2),
    jun_pro NUMERIC(12, 2),--2004
    jul NUMERIC(12, 2),
    jul_pro NUMERIC(12, 2),--2004
    aug NUMERIC(12, 2),
    aug_pro NUMERIC(12, 2),--2004
    sep NUMERIC(12, 2),
    sep_pro NUMERIC(12, 2),--2004
    oct NUMERIC(12, 2),
    oct_pro NUMERIC(12, 2),--2004
    nov NUMERIC(12, 2),
    nov_pro NUMERIC(12, 2),--2004
    dec NUMERIC(12, 2),
    dec_pro NUMERIC(12, 2),--2004
    total NUMERIC(12, 2),
    total_pro NUMERIC(12, 2),--2004
    
    contract_type TEXT --2004-2012
);


-- Step 1: Create a backup table
CREATE TEMP TABLE IF NOT EXISTS contribution_staging (
    ipf TEXT NOT NULL,
    ccc TEXT NOT NULL,
    
--    real_date_start_enrollment TEXT, --2004-2012
--    enrollment_register_date TEXT,--2004-2012
--    real_date_end_enrollment TEXT,--2004-2012
--    enrollment_leave_date TEXT,--2004-2012
--    contribution_group TEXT, --2004-2012
    
    year SMALLINT, --2004-2012

    jan NUMERIC(12, 2),
--    jan_pro NUMERIC(12, 2),--2004
    feb NUMERIC(12, 2),
--    feb_pro NUMERIC(12, 2),--2004
    mar NUMERIC(12, 2),
--    mar_pro NUMERIC(12, 2),--2004
    apr NUMERIC(12, 2),
--    apr_pro NUMERIC(12, 2),--2004
    may NUMERIC(12, 2),
--    may_pro NUMERIC(12, 2),--2004
    jun NUMERIC(12, 2),
--    jun_pro NUMERIC(12, 2),--2004
    jul NUMERIC(12, 2),
--    jul_pro NUMERIC(12, 2),--2004
    aug NUMERIC(12, 2),
--    aug_pro NUMERIC(12, 2),--2004
    sep NUMERIC(12, 2),
--    sep_pro NUMERIC(12, 2),--2004
    oct NUMERIC(12, 2),
--    oct_pro NUMERIC(12, 2),--2004
    nov NUMERIC(12, 2),
--    nov_pro NUMERIC(12, 2),--2004
    dec NUMERIC(12, 2),
--    dec_pro NUMERIC(12, 2),--2004
    total NUMERIC(12, 2)
--    total_pro NUMERIC(12, 2),--2004
    
--    contract_type TEXT --2004-2012
);

-- Step 2: Import data into contribution_backup
-- Ensure to modify the file path and repeat this step for all your CSV files
COPY contribution_staging (
    ipf, 
    ccc, 
--    real_date_start_enrollment, 
--    enrollment_register_date, 
--    real_date_end_enrollment, 
--    enrollment_leave_date, 
--    contribution_group,
    year, 
    jan, 
--    jan_pro, 
    feb, 
--    feb_pro, 
    mar, 
--    mar_pro, 
    apr, 
--    apr_pro, 
    may, 
--    may_pro, 
    jun, 
--    jun_pro, 
    jul, 
--    jul_pro, 
    aug, 
--    aug_pro, 
    sep, 
--    sep_pro, 
    oct, 
--    oct_pro, 
    nov, 
--    nov_pro, 
    dec, 
--    dec_pro, 
    total)
--    total_pro, 
--    contract_type
FROM :file_path WITH (FORMAT csv, DELIMITER ';');


-- Step 3: Insert and transform data into the final table
INSERT INTO mcvl:year.contribution (
    dataset,
    ipf, 
    ccc, 
--    real_date_start_enrollment, 
--    enrollment_register_date, 
--    real_date_end_enrollment, 
--    enrollment_leave_date, 
--    contribution_group,
    year, 
    jan, 
--    jan_pro, 
    feb, 
--    feb_pro, 
    mar, 
--    mar_pro, 
    apr, 
--    apr_pro, 
    may, 
--    may_pro, 
    jun, 
--    jun_pro, 
    jul, 
--    jul_pro, 
    aug, 
--    aug_pro, 
    sep, 
--    sep_pro, 
    oct, 
--    oct_pro, 
    nov, 
--    nov_pro, 
    dec, 
--    dec_pro, 
    total 
--    total_pro, 
--    contract_type
)
SELECT
    :year as dataset, -- Assuming :year is the year of the dataset being imported
    ipf,
    ccc,
--    mcvl.to_valid_date(real_date_start_enrollment) AS real_date_start_enrollment,
--    mcvl.to_valid_date(enrollment_register_date) AS enrollment_register_date,
--    mcvl.to_valid_date(real_date_end_enrollment) AS real_date_end_enrollment,
--    mcvl.to_valid_date(enrollment_leave_date) AS enrollment_leave_date,
--    contribution_group,
    year,
    jan / 100,
--    jan_pro / 100, 
    feb / 100,
--    feb_pro / 100,
    mar / 100,
--    mar_pro / 100,
    apr / 100,
--    apr_pro / 100,
    may / 100,
--    may_pro / 100,
    jun / 100,
--    jun_pro / 100,
    jul / 100,
--    jul_pro / 100,
    aug / 100,
--    aug_pro / 100,
    sep / 100,
--    sep_pro / 100,
    oct / 100,
--    oct_pro / 100,
    nov / 100,
--    nov_pro / 100,
    dec / 100,
--    dec_pro / 100,
    total / 100
--    total_pro / 100,
--    contract_type
FROM
    contribution_staging;


-- Step 4: Clean up
DROP TABLE IF EXISTS contribution_staging;

COMMIT;

