BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.pension (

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

);

CREATE TEMP TABLE IF NOT EXISTS pension_staging (
    ipf 				TEXT,
    year 				SMALLINT, --YYYY
--    pension_id 				TEXT, --2005-2022
    pension_type 			TEXT,
--    causing_person_situation 		TEXT, --2005-2022
    disability_degree 			TEXT,
    disability_date 			TEXT,
--    sovi_regulation 			TEXT, --2005-2022
--    type_of_minimum 			TEXT, --2005-2022
    pension_regime 			TEXT,
    start_date 				TEXT,
    regulation_base 			NUMERIC(12, 2),
    regulation_base_percentage 		NUMERIC(12, 2),
    contributed_years 			SMALLINT, --2004
    bonus_years 			TEXT,
--    contributed_years 			INTEGER, --2005-2022
    initial_pension 			NUMERIC(12, 2), --2004
    monthly_total 			NUMERIC(12, 2), --2004
    monthly_minimum_guarantee 		NUMERIC(12, 2), --2004
--    monthly_effective 			NUMERIC(12, 2), --2005-2022
    monthly_revaluation 		NUMERIC(12, 2),
--    monthly_minimum_guarantee 		NUMERIC(12, 2), --2005-2022
    monthly_other_supplements 		NUMERIC(12, 2),
--    monthly_total 			NUMERIC(12, 2), --2005-2022
    status_leave_date 			TEXT, --2004
    status_leave			TEXT, --2004
--    status	 			TEXT, --2005-2022
--    status_date 			TEXT, --2005-2022
    province	 			TEXT --2004-2005
--    province				TEXT, --2006-2022
/*    causing_person_holders		TEXT, --2005-2016
    international_agreement_prorrata	NUMERIC(12, 2), --2005-2022
    divorce_prorrata			NUMERIC(12, 2), --2005-2022
    total_reduction_coefficient		NUMERIC(12, 2), --2005-2022
    retirement_type			TEXT, --2005-2022
    retirement_part_coefficient		NUMERIC(12, 2), --2005-2022
    lifetime_benefit			TEXT, --2005-2022
    concurrence_with_external_benefit	TEXT, --2005-2022
    yearly_extra_pay			NUMERIC(12, 2), --2005-2016
    yearly_extra_pay_ipc		NUMERIC(12, 2), --2005-2016
    yearly_total_pay			NUMERIC(12, 2) --2005-2016*/
--    causing_person_birth_year		SMALLINT --2007-2022 -- YYYY 
--    limited_pension			TEXT --2009-2022
/*    max_limit_reduction_coefficient	NUMERIC(12, 2), --2013-2022
    pension_job_compatibility		TEXT, --2013-2022
    regular_retirement_date		TEXT, --2013-2022
    regular_contributed_months		INTEGER, --2013-2022
    contributed_months			INTEGER, --2013-2022
    contributed_years_percentage	NUMERIC(12, 2) --2013-2022*/
--    monthly_maternity_bonus		NUMERIC(12, 2), --2016-2022
--    monthly_maternity_bonus_percentage	NUMERIC(12, 2) --2016-2022
--    global_partiality_coefficient	NUMERIC(12, 2) --2017-2022
--    monthly_gender_bonus		NUMERIC(12, 2), --2021-2022
--    gender_bonus_children_number	SMALLINT --2021-2022
);

COPY pension_staging (
    ipf 				,
    year 				, --YYYY
--    pension_id 				, --2005-2022
    pension_type 			,
--    causing_person_situation 		, --2005-2022
    disability_degree 			,
    disability_date 			,
--    sovi_regulation 			, --2005-2022
--    type_of_minimum 			, --2005-2022
    pension_regime 			,
    start_date 				,
    regulation_base 			,
    regulation_base_percentage 		,
    contributed_years 			, --2004
    bonus_years 			,
--    contributed_years 			, --2005-2022
    initial_pension 			, --2004
    monthly_total 			, --2004
    monthly_minimum_guarantee 		, --2004
--    monthly_effective 			, --2005-2022
    monthly_revaluation 		,
--    monthly_minimum_guarantee 		, --2005-2022
    monthly_other_supplements 		,
--    monthly_total 			, --2005-2022
    status_leave_date 			, --2004
    status_leave			, --2004
--    status	 			, --2005-2022
--    status_date 			, --2005-2022
    province	 			 --2004-2005
--    province				, --2006-2022
/*    causing_person_holders		, --2005-2016
    international_agreement_prorrata	, --2005-2022
    divorce_prorrata			, --2005-2022
    total_reduction_coefficient		, --2005-2022
    retirement_type			, --2005-2022
    retirement_part_coefficient		, --2005-2022
    lifetime_benefit			, --2005-2022
    concurrence_with_external_benefit	, --2005-2022
    yearly_extra_pay			, --2005-2016
    yearly_extra_pay_ipc		, --2005-2016
    yearly_total_pay			 --2005-2016*/
--    causing_person_birth_year		 --2007-2022 -- YYYY 
--    limited_pension			 --2009-2022
/*    max_limit_reduction_coefficient	, --2013-2022
    pension_job_compatibility		, --2013-2022
    regular_retirement_date		, --2013-2022
    regular_contributed_months		, --2013-2022
    contributed_months			, --2013-2022
    contributed_years_percentage	 --2013-2022*/
--    monthly_maternity_bonus		, --2016-2022
--    monthly_maternity_bonus_percentage  --2016-2022
--    global_partiality_coefficient	 --2017-2022
--    monthly_gender_bonus		, --2021-2022
--    gender_bonus_children_number	 --2021-2022
)
FROM :file_path WITH (FORMAT csv, DELIMITER ';');

INSERT INTO mcvl:year.pension (
    dataset,
    
    ipf 				,
    year 				, --YYYY
--    pension_id 				, --2005-2022
    pension_type 			,
--    causing_person_situation 		, --2005-2022
    disability_degree 			,
    disability_date 			,
--    sovi_regulation 			, --2005-2022
--    type_of_minimum 			, --2005-2022
    pension_regime 			,
    start_date 				,
    regulation_base 			,
    regulation_base_percentage 		,
    contributed_years 			, --2004
    bonus_years 			,
--    contributed_years 			, --2005-2022
    initial_pension 			, --2004
    monthly_total 			, --2004
    monthly_minimum_guarantee 		, --2004
--    monthly_effective 			, --2005-2022
    monthly_revaluation 		,
--    monthly_minimum_guarantee 		, --2005-2022
    monthly_other_supplements 		,
--    monthly_total 			, --2005-2022
    status_leave_date 			, --2004
    status_leave			, --2004
--    status	 			, --2005-2022
--    status_date 			, --2005-2022
    province	 			 --2004-2005
--    province				, --2006-2022
/*    causing_person_holders		, --2005-2016
    international_agreement_prorrata	, --2005-2022
    divorce_prorrata			, --2005-2022
    total_reduction_coefficient		, --2005-2022
    retirement_type			, --2005-2022
    retirement_part_coefficient		, --2005-2022
    lifetime_benefit			, --2005-2022
    concurrence_with_external_benefit	, --2005-2022
    yearly_extra_pay			, --2005-2016
    yearly_extra_pay_ipc		, --2005-2016
    yearly_total_pay			 --2005-2016*/
--    causing_person_birth_year		 --2007-2022 -- YYYY 
--    limited_pension			 --2009-2022
/*    max_limit_reduction_coefficient	, --2013-2022
    pension_job_compatibility		, --2013-2022
    regular_retirement_date		, --2013-2022
    regular_contributed_months		, --2013-2022
    contributed_months			, --2013-2022
    contributed_years_percentage	 --2013-2022*/
--    monthly_maternity_bonus		, --2016-2022
--    monthly_maternity_bonus_percentage	 --2016-2022
--    global_partiality_coefficient	 --2017-2022
--    monthly_gender_bonus		, --2021-2022
--    gender_bonus_children_number	 --2021-2022
)
SELECT
    :year,
    
    ipf 							,
    year 							, --YYYY
    pension_id 							, --2005-2022
    pension_type 						,
    causing_person_situation 					, --2005-2022
    disability_degree 						,
    to_valid_date(disability_date)      			,
    sovi_regulation 						, --2005-2022
    type_of_minimum 						, --2005-2022
    pension_regime 						,
    to_valid_date(start_date)					,
    regulation_base/100 AS regulation_base			,
    regulation_base_percentage/100 AS regulation_base_percentage,
--    contributed_years 						, --2004
    bonus_years 						,
    contributed_years 						, --2005-2022
--    initial_pension/100 AS initial_pension			, --2004
--    monthly_total/100 AS monthly_total 				, --2004
--    monthly_minimum_guarantee/100 AS monthly_minimum_guarantee  , --2004
    monthly_effective/100 AS monthly_effective 			, --2005-2022
    monthly_revaluation/100 AS monthly_revaluation 		,
    monthly_minimum_guarantee/100 AS monthly_minimum_guarantee 	, --2005-2022
    monthly_other_supplements/100 AS monthly_other_supplements 	,
    monthly_total/100 AS monthly_total 				, --2005-2022
--    to_valid_date(status_leave_date)				, --2004
--    status_leave						, --2004
    status			 				, --2005-2022
    to_valid_date(status_date)					, --2005-2022
    province	 						, --2004-2005
--    province							, --2006-2022
    causing_person_holders					, --2005-2016
    international_agreement_prorrata/100 AS international_agreement_prorrata		, --2005-2022
    divorce_prorrata/100 AS divorce_prorrata						, --2005-2022
    total_reduction_coefficient/100 AS total_reduction_coefficient			, --2005-2022
    retirement_type									, --2005-2022
    retirement_part_coefficient/100 AS retirement_part_coefficient			, --2005-2022
    lifetime_benefit						, --2005-2022
    concurrence_with_external_benefit				, --2005-2022
    yearly_extra_pay/100 AS yearly_extra_pay			, --2005-2016
    yearly_extra_pay_ipc/100 AS yearly_extra_pay_ipc		, --2005-2016
    yearly_total_pay/100 AS yearly_total_pay			 --2005-2016
--    causing_person_birth_year					 --2007-2022 -- YYYY 
--    limited_pension						 --2009-2022 - 1/0
/*    max_limit_reduction_coefficient/100 AS max_limit_reduction_coefficient		, --2013-2022
    pension_job_compatibility					, --2013-2022
    to_valid_date(regular_retirement_date)			, --2013-2022
    regular_contributed_months					, --2013-2022
    contributed_months						, --2013-2022
    contributed_years_percentage/100 AS contributed_years_percentage			 --2013-2022*/
--    monthly_maternity_bonus/100 AS monthly_maternity_bonus				, --2016-2022
--    monthly_maternity_bonus_percentage/100 AS monthly_maternity_bonus_percentage	 --2016-2022
--    global_partiality_coefficient/100 AS global_partiality_coefficient			 --2017-2022
--    monthly_gender_bonus/100 AS monthly_gender_bonus		, --2021-2022
--    gender_bonus_children_number				 --2021-2022

FROM pension_staging;

DROP TABLE pension_staging;

-- After loading data, attach the table as a partition to the main table
ALTER TABLE mcvl.pension ATTACH PARTITION mcvl:year.pension FOR VALUES IN (:year);

COMMIT;
