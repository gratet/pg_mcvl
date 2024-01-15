
CREATE SCHEMA IF NOT EXISTS mcvl;

CREATE TABLE IF NOT EXISTS mcvl.pension (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import
    
    ipf 				TEXT,
    year 				SMALLINT, --YYYY
    pension_id 				TEXT, --2005-2022
    pension_type 			TEXT,
    causing_person_situation 		TEXT, --2005-2022
    disability_degree 			TEXT,
    disability_date 			DATE,
    sovi_regulation 			TEXT, --2005-2022
    type_of_minimum 			TEXT, --2005-2022
    pension_regime 			TEXT,
    start_date 				DATE,
    regulation_base 			NUMERIC(12, 2),
    regulation_base_percentage 		NUMERIC(12, 2),
--    contributed_years 			SMALLINT, --2004
    bonus_years 			TEXT,
    contributed_years 			SMALLINT, --2005-2022
    initial_pension 			NUMERIC(12, 2), --2004
--    monthly_total 			NUMERIC(12, 2), --2004
--    monthly_minimum_guarantee 		NUMERIC(12, 2), --2004
    monthly_effective 			NUMERIC(12, 2), --2005-2022
    monthly_revaluation 		NUMERIC(12, 2),
    monthly_minimum_guarantee 		NUMERIC(12, 2), --2005-2022
    monthly_other_supplements 		NUMERIC(12, 2),
    monthly_total 			NUMERIC(12, 2), --2005-2022
    status_leave_date 			DATE, --2004
    status_leave			TEXT, --2004
    status	 			TEXT, --2005-2022
    status_date 			DATE, --2005-2022
--    province	 			TEXT, --2004-2005
    province				TEXT, --2006-2022
    causing_person_holders		TEXT, --2005-2016
    international_agreement_prorrata	NUMERIC(12, 2), --2005-2022
    divorce_prorrata			NUMERIC(12, 2), --2005-2022
    total_reduction_coefficient		NUMERIC(12, 2), --2005-2022
    retirement_type			TEXT, --2005-2022
    retirement_part_coefficient		NUMERIC(12, 2), --2005-2022
    lifetime_benefit			TEXT, --2005-2022
    concurrence_with_external_benefit	TEXT, --2005-2022
    yearly_extra_pay			NUMERIC(12, 2), --2005-2016
    yearly_extra_pay_ipc		NUMERIC(12, 2), --2005-2016
    yearly_total_pay			NUMERIC(12, 2), --2005-2016
    causing_person_birth_year		SMALLINT, --2007-2022 -- YYYY 
    limited_pension			TEXT, --2009-2022
    max_limit_reduction_coefficient	NUMERIC(12, 2), --2013-2022
    pension_job_compatibility		TEXT, --2013-2022
    regular_retirement_date		DATE, --2013-2022
    regular_contributed_months		INTEGER, --2013-2022
    contributed_months			INTEGER, --2013-2022
    contributed_years_percentage	NUMERIC(12, 2), --2013-2022
    monthly_maternity_bonus		NUMERIC(12, 2), --2016-2022
    monthly_maternity_bonus_percentage	NUMERIC(12, 2), --2016-2022
    global_partiality_coefficient	NUMERIC(12, 2), --2017-2022
    monthly_gender_bonus		NUMERIC(12, 2), --2021-2022
    gender_bonus_children_number	SMALLINT --2021-2022

) PARTITION BY LIST (dataset);

