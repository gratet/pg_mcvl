
CREATE TABLE IF NOT EXISTS contribution (
    ipf TEXT NOT NULL,
    ccc TEXT NOT NULL,
    
    real_date_start_enrollment DATE NULL, --2004-2012
    enrollment_register_date DATE NULL,--2004-2012
    real_date_end_enrollment DATE NULL,--2004-2012
    enrollment_leave_date DATE NULL,--2004-2012
    
    year INTEGER, -- 4-digit number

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
    
    dataset TEXT NOT NULL, --Meta MCVL

    PRIMARY KEY (ipf, ccc, year),
    CONSTRAINT fk_person FOREIGN KEY (ipf, dataset) REFERENCES person(ipf, dataset)
);

