BEGIN;

CREATE SCHEMA IF NOT EXISTS mcvl:year;

CREATE TABLE IF NOT EXISTS mcvl:year.tax_data (

    dataset SMALLINT CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import

    ipf TEXT,
    employer_legal_type TEXT,
    paying_entity_id TEXT,
    province TEXT,
    retribution_type TEXT,
    retribution_subtype TEXT,
    monetary_retribution NUMERIC(12, 2), --2006-2015
    monetary_retribution_noil NUMERIC(12, 2), --2016-2022
    monetary_species_retribution_il NUMERIC(12, 2), --2016
    monetary_retribution_il NUMERIC(12, 2), --2017-2022
    withholding NUMERIC(12, 2), --2006-2015
    withholding_monetary_noil NUMERIC(12, 2), --2016-2022
    withholding_il NUMERIC(12, 2), --2016
    withholding_monetary_il NUMERIC(12, 2), --2017-2022
    species_retribution NUMERIC(12, 2), --2006-2015
    species_retribution_noil NUMERIC(12, 2), --2016-2022
    species_retribution_il NUMERIC(12, 2), --2017-2022
    set_monetary_retribution NUMERIC(12, 2), --2006-2015
    set_species_retribution_noil NUMERIC(12, 2), --2016-2022
    set_species_retribution_il NUMERIC(12, 2), --2017-2022
    get_monetary_retribution NUMERIC(12, 2), --2006-2015
    get_species_retribution_noil NUMERIC(12, 2), --2016-2022
    get_species_retribution_il NUMERIC(12, 2), --2016-2022
    autonomous_cities TEXT,
    birth_year INTEGER,
    family_status TEXT,
    disability TEXT,
    contract_type TEXT,
    work_activity_extension TEXT, --2006-2014
    mobility1 TEXT, --2006-2014
    mobility2 TEXT, --2015
    mobility3 TEXT, --2015-2022
    reductions NUMERIC(12, 2),
    deductible_expenses NUMERIC(12, 2),
    compensating_pensions NUMERIC(12, 2),
    child_support NUMERIC(12, 2),
    progeny_under3 INTEGER,
    progeny_under3_inc INTEGER,
    progeny_other INTEGER,
    progeny_other_inc INTEGER,
    disabled_progeny_33_65 INTEGER,
    disabled_progeny_33_66_inc INTEGER,
    disabled_progeny_33_66_mobility INTEGER,
    disabled_progeny_33_66_mobility_inc INTEGER,
    disabled_progeny_over_65 INTEGER,
    disabled_progeny_over_65_inc INTEGER,
    progeny_total INTEGER,
    ancestors_under_75 INTEGER,
    ancestors_under_75_inc INTEGER,
    ancestors_75 INTEGER,
    ancestors_75_inc INTEGER,
    disabled_ancestors_33_65 INTEGER,
    disabled_ancestors_33_65_inc INTEGER,
    disabled_ancestors_33_65_mobility INTEGER,
    disabled_ancestors_33_65_mobility_inc INTEGER,
    disabled_ancestors_over_65 INTEGER,
    disabled_ancestors_over_65_inc INTEGER,
    ancestors_total INTEGER
);

CREATE TEMP TABLE IF NOT EXISTS tax_data_staging (
    ipf TEXT,
    employer_legal_type TEXT,
    paying_entity_id TEXT,
    province TEXT,
    retribution_type TEXT,
    retribution_subtype TEXT,
    monetary_retribution NUMERIC(12, 2), --2006-2015
    -- monetary_retribution_noil NUMERIC(12, 2), --2016-2022
    -- monetary_species_retribution_il NUMERIC(12, 2), --2016
    -- monetary_retribution_il NUMERIC(12, 2), --2017-2022
    withholding NUMERIC(12, 2), --2006-2015
    -- withholding_monetary_noil NUMERIC(12, 2), --2016-2022
    -- withholding_il NUMERIC(12, 2), --2016
    -- withholding_monetary_il NUMERIC(12, 2), --2017-2022
    species_retribution NUMERIC(12, 2), --2006-2015
    -- species_retribution_noil NUMERIC(12, 2), --2016-2022
    -- species_retribution_il NUMERIC(12, 2), --2017-2022
    set_monetary_retribution NUMERIC(12, 2), --2006-2015
    -- set_species_retribution_noil NUMERIC(12, 2), --2016-2022
    -- set_species_retribution_il NUMERIC(12, 2), --2017-2022
    get_monetary_retribution NUMERIC(12, 2), --2006-2015
    -- get_species_retribution_noil NUMERIC(12, 2), --2016-2022
    -- get_species_retribution_il NUMERIC(12, 2), --2016-2022
    autonomous_cities TEXT,
    birth_year INTEGER,
    family_status TEXT,
    disability TEXT,
    contract_type TEXT,
    -- work_activity_extension TEXT, --2006-2014
    -- mobility1 TEXT, --2006-2014
    mobility2 TEXT, --2015
    mobility3 TEXT, --2015-2022
    reductions NUMERIC(12, 2),
    deductible_expenses NUMERIC(12, 2),
    compensating_pensions NUMERIC(12, 2),
    child_support NUMERIC(12, 2),
    progeny_under3 INTEGER,
    progeny_under3_inc INTEGER,
    progeny_other INTEGER,
    progeny_other_inc INTEGER,
    disabled_progeny_33_65 INTEGER,
    disabled_progeny_33_66_inc INTEGER,
    disabled_progeny_33_66_mobility INTEGER,
    disabled_progeny_33_66_mobility_inc INTEGER,
    disabled_progeny_over_65 INTEGER,
    disabled_progeny_over_65_inc INTEGER,
    progeny_total INTEGER,
    ancestors_under_75 INTEGER,
    ancestors_under_75_inc INTEGER,
    ancestors_75 INTEGER,
    ancestors_75_inc INTEGER,
    disabled_ancestors_33_65 INTEGER,
    disabled_ancestors_33_65_inc INTEGER,
    disabled_ancestors_33_65_mobility INTEGER,
    disabled_ancestors_33_65_mobility_inc INTEGER,
    disabled_ancestors_over_65 INTEGER,
    disabled_ancestors_over_65_inc INTEGER,
    ancestors_total INTEGER
);

COPY tax_data_staging (
    ipf,
    employer_legal_type,
    paying_entity_id,
    province,
    retribution_type,
    retribution_subtype,
    monetary_retribution NUMERIC(12, 2), --2006-2015
    -- monetary_retribution_noil, --2016-2022
    -- monetary_species_retribution_il NUMERIC(12, 2), --2016
    -- monetary_retribution_il, --2017-2022
    withholding NUMERIC(12, 2), --2006-2015
    -- withholding_monetary_noil, --2016-2022
    -- withholding_il NUMERIC(12, 2), --2016
    -- withholding_monetary_il, --2017-2022
    species_retribution NUMERIC(12, 2), --2006-2015
    -- species_retribution_noil, --2016-2022
    -- species_retribution_il, --2017-2022
    set_monetary_retribution NUMERIC(12, 2), --2006-2015
    -- set_species_retribution_noil, --2016-2022
    -- set_species_retribution_il, --2017-2022
    get_monetary_retribution NUMERIC(12, 2), --2006-2015
    -- get_species_retribution_noil, --2016-2022
    -- get_species_retribution_il, --2016-2022
    autonomous_cities,
    birth_year,
    family_status,
    disability,
    contract_type,
    -- work_activity_extension TEXT, --2006-2014
    -- mobility1 TEXT, --2006-2014
    mobility2 TEXT, --2015
    mobility3, --2015-2022
    reductions,
    deductible_expenses,
    compensating_pensions,
    child_support,
    progeny_under3,
    progeny_under3_inc,
    progeny_other,
    progeny_other_inc,
    disabled_progeny_33_65,
    disabled_progeny_33_66_inc,
    disabled_progeny_33_66_mobility,
    disabled_progeny_33_66_mobility_inc,
    disabled_progeny_over_65,
    disabled_progeny_over_65_inc,
    progeny_total,
    ancestors_under_75,
    ancestors_under_75_inc,
    ancestors_75,
    ancestors_75_inc,
    disabled_ancestors_33_65,
    disabled_ancestors_33_65_inc,
    disabled_ancestors_33_65_mobility,
    disabled_ancestors_33_65_mobility_inc,
    disabled_ancestors_over_65,
    disabled_ancestors_over_65_inc,
    ancestors_total
)
FROM :file_path WITH (FORMAT csv, DELIMITER ';');

INSERT INTO mcvl:year.tax_data (
    dataset,
    ipf,
    employer_legal_type,
    paying_entity_id,
    province,
    retribution_type,
    retribution_subtype,
    monetary_retribution, --2006-2015
    -- monetary_retribution_noil, --2016-2022
    -- monetary_species_retribution_il, --2016
    -- monetary_retribution_il, --2017-2022
    withholding, --2006-2015
    -- withholding_monetary_noil, --2016-2022
    -- withholding_il, --2016
    -- withholding_monetary_il, --2017-2022
    species_retribution, --2006-2015
    -- species_retribution_noil, --2016-2022
    -- species_retribution_il, --2017-2022
    set_monetary_retribution, --2006-2015
    -- set_species_retribution_noil, --2016-2022
    -- set_species_retribution_il,--2017-2022
    get_monetary_retribution, --2006-2015
    -- get_species_retribution_noil, --2016-2022
    -- get_species_retribution_il, --2016-2022
    autonomous_cities,
    birth_year,
    family_status,
    disability,
    contract_type,
    -- work_activity_extension, --2006-2014
    -- mobility1, --2006-2014
    mobility2, --2015
    mobility3, --2015-2022
    reductions,
    deductible_expenses,
    compensating_pensions,
    child_support,
    progeny_under3,
    progeny_under3_inc,
    progeny_other,
    progeny_other_inc,
    disabled_progeny_33_65,
    disabled_progeny_33_66_inc,
    disabled_progeny_33_66_mobility,
    disabled_progeny_33_66_mobility_inc,
    disabled_progeny_over_65,
    disabled_progeny_over_65_inc,
    progeny_total,
    ancestors_under_75,
    ancestors_under_75_inc,
    ancestors_75,
    ancestors_75_inc,
    disabled_ancestors_33_65,
    disabled_ancestors_33_65_inc,
    disabled_ancestors_33_65_mobility,
    disabled_ancestors_33_65_mobility_inc,
    disabled_ancestors_over_65,
    disabled_ancestors_over_65_inc,
    ancestors_total
)
SELECT
    :year,
    ipf,
    employer_legal_type,
    paying_entity_id,
    province,
    retribution_type,
    retribution_subtype,
    -- monetary_retribution/100 AS monetary_retribution, --2006-2015
    monetary_retribution_noil/100 AS monetary_retribution_noil, --2016-2022
    monetary_species_retribution_il/100 AS monetary_species_retribution_il, --2016
    -- monetary_retribution_il/100 AS monetary_retribution_il, --2017-2022
    -- withholding/100 AS withholding, --2006-2015
    withholding_monetary_noil/100 AS withholding_monetary_noil, --2016-2022
    withholding_il/100 AS withholding_il, --2016
    withholding_monetary_il/100 AS withholding_monetary_il, --2017-2022
    -- species_retribution/100 AS species_retribution, --2006-2015
    species_retribution_noil/100 AS species_retribution_noil, --2016-2022
    species_retribution_il/100 AS species_retribution_il, --2017-2022
    -- set_monetary_retribution/100 AS set_monetary_retribution, --2006-2015
    set_species_retribution_noil/100 AS set_species_retribution_noil, --2016-2022
    set_species_retribution_il/100 AS set_species_retribution_il,--2017-2022
    -- get_monetary_retribution/100 AS get_monetary_retribution, --2006-2015
    get_species_retribution_noil/100 AS get_species_retribution_noil, --2016-2022
    get_species_retribution_il/100 AS get_species_retribution_il, --2016-2022
    autonomous_cities,
    birth_year,
    family_status,
    disability,
    contract_type,
    -- work_activity_extension, --2006-2014
    -- mobility1, --2006-2014
    -- mobility2, --2015
    mobility3, --2015-2022
    reductions/100 AS reductions,
    deductible_expenses/100 AS deductible_expenses,
    compensating_pensions/100 AS compensating_pensions,
    child_support/100 AS child_support,
    progeny_under3,
    progeny_under3_inc,
    progeny_other,
    progeny_other_inc,
    disabled_progeny_33_65,
    disabled_progeny_33_66_inc,
    disabled_progeny_33_66_mobility,
    disabled_progeny_33_66_mobility_inc,
    disabled_progeny_over_65,
    disabled_progeny_over_65_inc,
    progeny_total,
    ancestors_under_75,
    ancestors_under_75_inc,
    ancestors_75,
    ancestors_75_inc,
    disabled_ancestors_33_65,
    disabled_ancestors_33_65_inc,
    disabled_ancestors_33_65_mobility,
    disabled_ancestors_33_65_mobility_inc,
    disabled_ancestors_over_65,
    disabled_ancestors_over_65_inc,
    ancestors_total
FROM tax_data_staging;

DROP TABLE tax_data_staging;

-- After loading data, attach the table as a partition to the main table
ALTER TABLE mcvl.tax_data ATTACH PARTITION mcvl:year.tax_data FOR VALUES IN (:year);

COMMIT;
