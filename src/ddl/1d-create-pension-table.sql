
CREATE TABLE IF NOT EXISTS pension (
    ipf TEXT,
    year INTEGER,
    pension_id TEXT, -- 2005-2019
    pension_type TEXT,
    causing_person_situation TEXT, -- 2005-2019
    disability_degree TEXT,
    disability_date DATE,
    sovi_regulation TEXT, -- 2005-2019
    type_of_minimum TEXT, -- 2005-2019
    pension_regime TEXT,
    start_date DATE,
    regulation_base TEXT,
    regulation_base_percentage TEXT,
    contributed_years TEXT, -- reordered since 2005
    bonus_years TEXT,
    initial_pension TEXT, -- 2004
    monthly_total TEXT, -- reordered since 2005
    monthly_minimum_guarantee TEXT, -- reordered since 2005
    monthly_effective TEXT, -- 2005-2019
    monthly_revaluation TEXT,
    monthly_other_supplements TEXT,
    status_date DATE, -- reordered since 2005
    status TEXT, -- reordered since 2005
    province TEXT -- different meanings since 2006
    causing_person_holders			TEXT, --2005-2016
    international_agreement_prorrata	TEXT, --2005-2019
    divorce_prorrata			TEXT, --2005-2019
    total_reduction_coefficient		TEXT, --2005-2019
    retirement_type			TEXT, --2005-2019
    retirement_part_coefficient		TEXT, --2005-2019
    lifetime_benefit			TEXT, --2005-2019
    concurrence_with_external_benefit	TEXT, --2005-2019
    yearly_extra_pay			TEXT, --2005-2016
    yearly_extra_pay_ipc			TEXT, --2005-2016
    yearly_total_pay			TEXT, --2005-2016 
    causing_person_birth_year		TEXT, --2007-2019
    limited_pension			TEXT, --2009-2019
    max_limit_reduction_coefficient	TEXT, --2013-2019
    pension_job_compatibility		TEXT, --2013-2019
    regular_retirement_date		TEXT, --2013-2019
    regular_contributed_months		TEXT, --2013-2019
    contributed_months			TEXT, --2013-2019
    contributed_years_percentage		TEXT, --2013-2019
    monthly_maternity_bonus		TEXT, --2016-2019
    monthly_maternity_bonus_percentage	TEXT, --2016-2019
    global_partiality_coefficient		TEXT, --2017-2019
    
    dataset TEXT --Meta MCVL
);

