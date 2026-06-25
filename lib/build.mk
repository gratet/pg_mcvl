
#--------------
# Main targets
#--------------
db_raw      := $(outputs_dir)/mcvl$(sample_year)$(sample_size).db-raw
db          := $(outputs_dir)/mcvl$(sample_year)$(sample_size).db


#-------------
# Source data
#-------------

# SQL
ifeq ($(sample_year), 2020)
	sql_create := $(ddl_dir)/1-create-person_2005-2020.sql \
			$(ddl_dir)/2-create-enrollment_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_1_12_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_13_2013-2020.sql \
			$(ddl_dir)/4-create-pension_2017-2020.sql \
			$(ddl_dir)/5-create-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-create-tax-data_2017-2020.sql
	sql_setup := $(ddl_dir)/1-setup-person_2005-2020.sql \
			$(ddl_dir)/2-setup-enrollment_2013-2020.sql \
			$(ddl_dir)/3-setup-contribution_2013-2020.sql \
			$(ddl_dir)/4-setup-pension_2017-2020.sql \
			$(ddl_dir)/5-setup-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-setup-tax-data_2017-2020.sql\
			$(ddl_dir)/indexes.sql
else ifeq ($(sample_year), 2019)
	sql_create := $(ddl_dir)/1-create-person_2005-2020.sql \
			$(ddl_dir)/2-create-enrollment_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_1_12_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_13_2013-2020.sql \
			$(ddl_dir)/4-create-pension_2017-2020.sql \
			$(ddl_dir)/5-create-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-create-tax-data_2017-2020.sql
	sql_setup := $(ddl_dir)/1-setup-person_2005-2020.sql \
			$(ddl_dir)/2-setup-enrollment_2013-2020.sql \
			$(ddl_dir)/3-setup-contribution_2013-2020.sql \
			$(ddl_dir)/4-setup-pension_2017-2020.sql \
			$(ddl_dir)/5-setup-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-setup-tax-data_2017-2020.sql\
			$(ddl_dir)/indexes.sql
else ifeq ($(sample_year), 2018)
	sql_create := $(ddl_dir)/1-create-person_2005-2020.sql \
			$(ddl_dir)/2-create-enrollment_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_1_12_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_13_2013-2020.sql \
			$(ddl_dir)/4-create-pension_2017-2020.sql \
			$(ddl_dir)/5-create-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-create-tax-data_2017-2020.sql
	sql_setup := $(ddl_dir)/1-setup-person_2005-2020.sql \
			$(ddl_dir)/2-setup-enrollment_2013-2020.sql \
			$(ddl_dir)/3-setup-contribution_2013-2020.sql \
			$(ddl_dir)/4-setup-pension_2017-2020.sql \
			$(ddl_dir)/5-setup-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-setup-tax-data_2017-2020.sql\
			$(ddl_dir)/indexes.sql

else ifeq ($(sample_year), 2013)
	sql_create := $(ddl_dir)/1-create-person_2005-2020.sql \
			$(ddl_dir)/2-create-enrollment_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_1_12_2013-2020.sql \
			$(ddl_dir)/3-create-contribution_13_2013-2020.sql \
			$(ddl_dir)/4-create-pension_2013-2015.sql \
			$(ddl_dir)/5-create-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-create-tax-data_2006-2014.sql
	sql_setup := $(ddl_dir)/1-setup-person_2005-2020.sql \
			$(ddl_dir)/2-setup-enrollment_2013-2020.sql \
			$(ddl_dir)/3-setup-contribution_2013-2020.sql \
			$(ddl_dir)/4-setup-pension_2013-2015.sql \
			$(ddl_dir)/5-setup-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-setup-tax-data_2006-2014.sql\
			$(ddl_dir)/indexes.sql

else ifeq ($(sample_year), 2008)
	sql_create := $(ddl_dir)/1-create-person_2005-2020.sql \
			$(ddl_dir)/2-create-enrollment_2008.sql \
			$(ddl_dir)/3-create-contribution_1_12_2005-2012.sql \
			$(ddl_dir)/3-create-contribution_13_2004-2008.sql \
			$(ddl_dir)/4-create-pension_2007-2008.sql \
			$(ddl_dir)/5-create-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-create-tax-data_2006-2014.sql
	sql_setup := $(ddl_dir)/1-setup-person_2005-2020.sql \
			$(ddl_dir)/2-setup-enrollment_2008.sql \
			$(ddl_dir)/3-setup-contribution_2009-2012.sql \
			$(ddl_dir)/4-setup-pension_2007-2008.sql \
			$(ddl_dir)/5-setup-cohabitating_2005-2020.sql \
			$(ddl_dir)/6-setup-tax-data_2006-2014.sql\
			$(ddl_dir)/indexes.sql

else

endif




# personal files
person_files := $(wildcard $(data_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_person)_$(mcvl_df).$(mcvl_ext))
sampled_person_files := $(subst $(data_dir),$(sampled_files_dir),$(person_files))
sampled_person_flags := $(subst .$(mcvl_ext),.loaded,$(sampled_person_files))

# enrollment files
enrollment_files := $(wildcard $(data_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_enrollment)*_$(mcvl_df).$(mcvl_ext))
sampled_enrollment_files := $(subst $(data_dir),$(sampled_files_dir),$(enrollment_files))
sampled_enrollment_flags := $(subst .$(mcvl_ext),.loaded,$(sampled_enrollment_files))

# contribution files
contribution_files := $(wildcard $(data_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)*_$(mcvl_df).$(mcvl_ext))
sampled_contribution_files := $(subst $(data_dir),$(sampled_files_dir),$(contribution_files))
sampled_contribution_flags := $(subst .$(mcvl_ext),.loaded,$(sampled_contribution_files))

# pension files
pension_files := $(wildcard $(data_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_pension)*_$(mcvl_df).$(mcvl_ext))
sampled_pension_files := $(subst $(data_dir),$(sampled_files_dir),$(pension_files))
sampled_pension_flags := $(subst .$(mcvl_ext),.loaded,$(sampled_pension_files))

# cohabitating files
cohabitating_files := $(wildcard $(data_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_cohabitating)*_$(mcvl_df).$(mcvl_ext))
sampled_cohabitating_files := $(subst $(data_dir),$(sampled_files_dir),$(cohabitating_files))
sampled_cohabitating_flags := $(subst .$(mcvl_ext),.loaded,$(sampled_cohabitating_files))

# tax data files
tax_data_files := $(wildcard $(data_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_tax_data)*_$(mcvl_df).$(mcvl_ext))
sampled_tax_data_files := $(subst $(data_dir),$(sampled_files_dir),$(tax_data_files))
sampled_tax_data_flags := $(subst .$(mcvl_ext),.loaded,$(sampled_tax_data_files))

# Legacy note: automate import of lookup tables
#lookup_tables 		:= $(wildcard $(lookup_dir)/*.csv
#lookup_tables_flags 	:= $(subst .csv,.loaded,$(lookup_tables))


#-------
# RULES
#-------

.PHONY:1-sample
## Sample source files (eg 'make 1-sample sample_size=1000 sample_year=2018' OR simply 'make 1-sample').
1-sample: $(sampled_person_files) $(sampled_enrollment_files) $(sampled_contribution_files) $(sampled_pension_files) $(sampled_cohabitating_files) $(sampled_tax_data_files) | checkdirs
	@echo "===================="; \
	echo "Total files sampled: $(words $(sampled_person_files) $(sampled_enrollment_files) $(sampled_contribution_files) $(sampled_pension_files) $(sampled_cohabitating_files) $(sampled_tax_data_files)) \
	($(words $(sampled_person_files)) person + $(words $(sampled_enrollment_files)) Enrollment)"; \
	echo ""

# Pattern rule for sampling
# There are no headers
$(sampled_files_dir)/%.$(mcvl_ext): $(data_dir)/%.$(mcvl_ext) | checkdirs
ifeq ($(sample_size), )
	ln $< $@;
else
	head -n $(sample_size) $< | tail -n +2 > $@;
endif


.PHONY:2-build
## Builds a spatial database, then load raw data and some resources.
2-build: $(db_raw) $(sampled_person_files) $(sampled_enrollment_files) $(sampled_contribution_files) $(sampled_pension_files) $(sampled_cohabitating_files) $(sampled_tax_data_files) $(sampled_person_flags) $(sampled_enrollment_flags) $(sampled_contribution_flags) $(sampled_pension_flags) $(sampled_cohabitating_flags) $(sampled_tax_data_flags) 


$(db_raw): $(sql_create)
	cat $^ > temp
	spatialite $@ < temp >/dev/null
	rm temp
	echo '.separator "\t"\n.import res/lookup/1_id_type.csv id_type' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/2_nationality.csv nationality' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/3_province.csv province' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/4_education_level.csv education_level' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/5_contribution_regime.csv contribution_regime' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/6_contribution_group.csv contribution_group' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/7_contract_type.csv contract_type' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/8_end_enrrolment_cause_since_2013.csv end_enrrolment_cause_since_2013' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/9_end_enrrolment_cause_2007_2012.csv end_enrrolment_cause_2007_2012' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/10_type_of_contractual_relationship.csv type_of_contractual_relationship' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/11_contribution_account_special_colective.csv contribution_account_special_colective' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/12_employer_id_type.csv employer_id_type' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/13_employer_legal_type.csv employer_legal_type' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/14_relationship_other_entities.csv relationship_other_entities' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/15_general_contribution_base_per_year.csv general_contribution_base_per_year' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/16_type_of_pension.csv type_of_pension' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/17_disability_degree.csv disability_degree' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/18_type_of_minimum.csv type_of_minimum' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/19_pension_regime.csv pension_regime' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/20_pension_status.csv pension_status' | sqlite3 $(db_raw)
	echo '.separator "\t"\n.import res/lookup/21_retirement_type.csv retirement_type' | sqlite3 $(db_raw)
	

# rule for importing person data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_person)_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_person)_$(mcvl_df).$(mcvl_ext)
	echo $<
	echo '.separator ";"\n.import $< person' | sqlite3 $(db_raw)

# pattern rule for importing enrollment data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_enrollment)%_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_enrollment)%_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< enrollment' | sqlite3 $(db_raw)


# Legacy note: Contribution to pattern rules
# pattern rule for importing contribution_1_12 data
#$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)%_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)%_$(mcvl_df).$#(mcvl_ext)
#	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)


# rules for importing contribution_1_12 data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)1_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)1_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)

$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)2_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)2_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)

$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)3_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)3_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)4_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)4_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)5_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)5_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)6_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)6_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)7_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)7_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)8_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)8_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)9_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)9_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)10_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)10_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)11_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)11_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)12_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)12_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_1_12' | sqlite3 $(db_raw)
	

	
# rule for importing contribution_13 data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)13_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_contribution)13_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< contribution_13' | sqlite3 $(db_raw)

# rule for importing pension data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_pension)_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_pension)_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< pension' | sqlite3 $(db_raw)

# rule for importing cohabitating data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_cohabitating)_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_cohabitating)_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< cohabitating' | sqlite3 $(db_raw)

# rule for importing tax_data
$(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_tax_data)_$(mcvl_df).loaded: $(sampled_files_dir)/$(mcvl_prefix)$(sample_year)$(mcvl_tax_data)_$(mcvl_df).$(mcvl_ext)
	echo '.separator ";"\n.import $< tax_data' | sqlite3 $(db_raw)
	

# Legacy note: IMPORT LOOKUP TABLES, but AUTOMATED by pattern rules.
# Legacy note: Execute setup sqls but one by one to prevent memory issues.


.PHONY:3-setup
## Database setup from SQL scripts (eg rename, select, filter, index, vacuum...).
3-setup: 1-sample 2-build $(db)

$(db): $(db_raw) $(sql_setup)
	cp $< $@
#	cat $(filter-out $<, $^) > temp
#	spatialite $@ < temp >/dev/null
#	rm temp
	spatialite $@ < $(word 2,$^);
	spatialite $@ < $(word 3,$^);
	spatialite $@ < $(word 4,$^);
	spatialite $@ < $(word 5,$^);
	spatialite $@ < $(word 6,$^);
	spatialite $@ < $(word 7,$^);
	chmod 400 $(db)

