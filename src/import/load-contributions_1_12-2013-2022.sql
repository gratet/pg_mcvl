BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.contribution (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import
    
    ipf TEXT NOT NULL,
    ccc TEXT NOT NULL,
    
    real_date_start_enrollment DATE, --2004-2012
    enrollment_register_date DATE,--2004-2012
    real_date_end_enrollment DATE,--2004-2012
    enrollment_leave_date DATE,--2004-2012
    
    year SMALLINT, --2004-2012

    jan NUMERIC,
    jan_pro NUMERIC,--2004
    feb NUMERIC,
    feb_pro NUMERIC,--2004
    mar NUMERIC,
    mar_pro NUMERIC,--2004
    apr NUMERIC,
    apr_pro NUMERIC,--2004
    may NUMERIC,
    may_pro NUMERIC,--2004
    jun NUMERIC,
    jun_pro NUMERIC,--2004
    jul NUMERIC,
    jul_pro NUMERIC,--2004
    aug NUMERIC,
    aug_pro NUMERIC,--2004
    sep NUMERIC,
    sep_pro NUMERIC,--2004
    oct NUMERIC,
    oct_pro NUMERIC,--2004
    nov NUMERIC,
    nov_pro NUMERIC,--2004
    dec NUMERIC,
    dec_pro NUMERIC,--2004
    total NUMERIC,
    total_pro NUMERIC,--2004
    
    contract_type TEXT --2004-2012
);


-- Step 1: Create a backup table
CREATE TEMP TABLE IF NOT EXISTS contribution_staging (
    ipf TEXT NOT NULL,
    ccc TEXT NOT NULL,
    
--    real_date_start_enrollment DATE, --2004-2012
--    enrollment_register_date DATE,--2004-2012
--    real_date_end_enrollment DATE,--2004-2012
--    enrollment_leave_date DATE,--2004-2012
    
    year SMALLINT, --2004-2012

    jan NUMERIC,
--    jan_pro NUMERIC,--2004
    feb NUMERIC,
--    feb_pro NUMERIC,--2004
    mar NUMERIC,
--    mar_pro NUMERIC,--2004
    apr NUMERIC,
--    apr_pro NUMERIC,--2004
    may NUMERIC,
--    may_pro NUMERIC,--2004
    jun NUMERIC,
--    jun_pro NUMERIC,--2004
    jul NUMERIC,
--    jul_pro NUMERIC,--2004
    aug NUMERIC,
--    aug_pro NUMERIC,--2004
    sep NUMERIC,
--    sep_pro NUMERIC,--2004
    oct NUMERIC,
--    oct_pro NUMERIC,--2004
    nov NUMERIC,
--    nov_pro NUMERIC,--2004
    dec NUMERIC,
--    dec_pro NUMERIC,--2004
    total NUMERIC
--    total_pro NUMERIC,--2004
    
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
--    to_valid_date(real_date_start_enrollment) AS real_date_start_enrollment,
--    to_valid_date(enrollment_register_date) AS enrollment_register_date,
--    to_valid_date(real_date_end_enrollment) AS real_date_end_enrollment,
--    to_valid_date(enrollment_leave_date) AS enrollment_leave_date,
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

