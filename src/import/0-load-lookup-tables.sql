
-- /project folder is created in the docker compose file

COPY id_type FROM '/project/res/lookup/1_id_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY nationality FROM '/project/res/lookup/2_nationality.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY province FROM '/project/res/lookup/3_province.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY education_level FROM '/project/res/lookup/4_education_level.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY contribution_regime FROM '/project/res/lookup/5_contribution_regime.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY contribution_group FROM '/project/res/lookup/6_contribution_group.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY contract_type FROM '/project/res/lookup/7_contract_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY end_enrrolment_cause_since_2013 FROM '/project/res/lookup/8_end_enrrolment_cause_since_2013.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY end_enrrolment_cause_2007_2012 FROM '/project/res/lookup/9_end_enrrolment_cause_2007_2012.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY type_of_contractual_relationship FROM '/project/res/lookup/10_type_of_contractual_relationship.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY contribution_account_special_colective FROM '/project/res/lookup/11_contribution_account_special_colective.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY employer_id_type FROM '/project/res/lookup/12_employer_id_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY employer_legal_type FROM '/project/res/lookup/13_employer_legal_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY relationship_other_entities FROM '/project/res/lookup/14_relationship_other_entities.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY general_contribution_base_per_year FROM '/project/res/lookup/15_general_contribution_base_per_year.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY type_of_pension FROM '/project/res/lookup/16_type_of_pension.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY disability_degree FROM '/project/res/lookup/17_disability_degree.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY type_of_minimum FROM '/project/res/lookup/18_type_of_minimum.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY pension_regime FROM '/project/res/lookup/19_pension_regime.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY pension_status FROM '/project/res/lookup/20_pension_status.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);
COPY retirement_type FROM '/project/res/lookup/21_retirement_type.csv' WITH (FORMAT csv, DELIMITER E'\t', HEADER);

