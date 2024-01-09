
CREATE TABLE IF NOT EXISTS pension (

    dataset INTEGER CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import

    ipf 				TEXT,
    year 				INTEGER, --YYYY
    pension_id 				TEXT, --2005-2019
    pension_type 			TEXT,
    causing_person_situation 		TEXT, --2005-2019
    disability_degree 			TEXT,
    disability_date 			DATE,
    sovi_regulation 			TEXT, --2005-2019
    type_of_minimum 			TEXT, --2005-2019
    pension_regime 			TEXT,
    start_date 				DATE,
    regulation_base 			NUMERIC,
    regulation_base_percentage 		NUMERIC,
    contributed_years 			INTEGER, --reordered since 2005
    bonus_years 			TEXT,
    initial_pension 			NUMERIC, --2004
    monthly_total 			NUMERIC, --reordered since 2005
    monthly_minimum_guarantee 		NUMERIC, --reordered since 2005
    monthly_effective 			NUMERIC, --2005-2019
    monthly_revaluation 		NUMERIC,
    monthly_other_supplements 		NUMERIC,
    status_date 			DATE, --reordered since 2005
    status 				TEXT, --reordered since 2005
    province 				TEXT, --different meanings since 2006
    causing_person_holders		TEXT, --2005-2016
    international_agreement_prorrata	NUMERIC, --2005-2019
    divorce_prorrata			NUMERIC, --2005-2019
    total_reduction_coefficient		NUMERIC, --2005-2019
    retirement_type			TEXT, --2005-2019
    retirement_part_coefficient		NUMERIC, --2005-2019
    lifetime_benefit			TEXT, --2005-2019
    concurrence_with_external_benefit	TEXT, --2005-2019
    yearly_extra_pay			NUMERIC, --2005-2016
    yearly_extra_pay_ipc		NUMERIC, --2005-2016
    yearly_total_pay			NUMERIC, --2005-2016 
    causing_person_birth_year		INTEGER, -- 2007-2019 -- YYYY 
    limited_pension			TEXT, --2009-2019
    max_limit_reduction_coefficient	NUMERIC, --2013-2019
    pension_job_compatibility		TEXT, --2013-2019
    regular_retirement_date		DATE, --2013-2019
    regular_contributed_months		INTEGER, --2013-2019
    contributed_months			INTEGER, --2013-2019
    contributed_years_percentage	NUMERIC, --2013-2019
    monthly_maternity_bonus		NUMERIC, --2016-2019
    monthly_maternity_bonus_percentage	NUMERIC, --2016-2019
    global_partiality_coefficient	NUMERIC --2017-2019    
);

