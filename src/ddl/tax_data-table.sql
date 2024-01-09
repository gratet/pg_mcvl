
CREATE TABLE IF NOT EXISTS tax_data (

    dataset INTEGER CHECK (dataset >= 1000 AND dataset <= 9999) NOT NULL, --Meta MCVL, inserted in bulk import

    ipf TEXT,
    employer_legal_type TEXT,
    paying_entity_id TEXT,
    province TEXT,
    retribution_type TEXT,
    retribution_subtype TEXT,
    monetary_retribution NUMERIC, --2006-2015
    monetary_retribution_noil NUMERIC, --2016-2019
    monetary_species_retribution_il NUMERIC, --2016
    monetary_retribution_il NUMERIC, --2017-2019
    withholding NUMERIC, --2006-2015
    withholding_monetary_noil NUMERIC, --2016-2019
    withholding_il NUMERIC, --2016
    withholding_monetary_il NUMERIC, --2019
    species_retribution NUMERIC, --2006-2015
    species_retribution_noil NUMERIC, --2016-2019
    species_retribution_il NUMERIC, --2019
    set_monetary_retribution NUMERIC, --2006-2015
    set_species_retribution_noil NUMERIC, --2016-2019
    set_species_retribution_il NUMERIC, --2019
    get_monetary_retribution NUMERIC, --2006-2015
    get_species_retribution_noil NUMERIC, --2016-2019
    get_species_retribution_il NUMERIC, --2016-2019
    autonomous_cities TEXT,
    birth_year INTEGER,
    family_status TEXT,
    disability TEXT,
    contract_type TEXT,
    work_activity_extension TEXT, --2006-2014
    mobility1 TEXT, --2006-2014
    mobility2 TEXT, --2015
    mobility3 TEXT, --2015-2019
    reductions NUMERIC,
    deductible_expenses NUMERIC,
    compensating_pensions NUMERIC,
    child_support NUMERIC,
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

