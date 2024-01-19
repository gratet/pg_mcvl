
CREATE SCHEMA IF NOT EXISTS mcvl;

CREATE TABLE IF NOT EXISTS mcvl.contribution (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import
    
    ipf TEXT NOT NULL,
    ccc TEXT NOT NULL,
    
    real_date_start_enrollment DATE, --2004-2012
    enrollment_register_date DATE,--2004-2012
    real_date_end_enrollment DATE,--2004-2012
    enrollment_leave_date DATE,--2004-2012
    contribution_group TEXT, --2004-2012
    
    year SMALLINT, --2004-2012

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
    
) PARTITION BY LIST (dataset);

