--attach 'mcvl2013.db' as mcvl2013;
--attach 'mcvl2008.db' as mcvl2008;

WITH persons AS(
	SELECT p19.ipf,
        	EXTRACT(YEAR FROM DATE '2020-12-31') - EXTRACT(YEAR FROM p20.birth_date) AS age20,
        	EXTRACT(YEAR FROM DATE '2019-12-31') - EXTRACT(YEAR FROM p19.birth_date) AS age19,
        	EXTRACT(YEAR FROM DATE '2013-12-31') - EXTRACT(YEAR FROM p13.birth_date) AS age13,
        	EXTRACT(YEAR FROM DATE '2008-12-31') - EXTRACT(YEAR FROM p08.birth_date) AS age08,
		p20.gender AS sex20,
		p19.gender AS sex19,
		p13.gender AS sex13,
		p08.gender AS sex08,
		CASE WHEN p20.nationality = 'N00' THEN '01' WHEN p20.nationality = 'N01' THEN '02' ELSE substring(p20.nationality from 2 for 3) END AS nation20,
		CASE WHEN p19.nationality = 'N00' THEN '01' WHEN p19.nationality = 'N01' THEN '02' ELSE substring(p19.nationality from 2 for 3) END AS nation19,
		CASE WHEN p13.nationality = 'N00' THEN '01' WHEN p13.nationality = 'N01' THEN '02' ELSE substring(p13.nationality from 2 for 3) END AS nation13,
		CASE WHEN p08.nationality = 'N00' THEN '01' WHEN p08.nationality = 'N01' THEN '02' ELSE substring(p08.nationality from 2 for 3) END AS nation08,
		
		-- Spain or other
		CASE WHEN p20.nationality IS NULL THEN NULL WHEN p20.nationality = 'N00' THEN '1' ELSE '2' END AS nation20s,
		CASE WHEN p19.nationality IS NULL THEN NULL WHEN p19.nationality = 'N00' THEN '1' ELSE '2' END AS nation19s,
		CASE WHEN p13.nationality IS NULL THEN NULL WHEN p13.nationality = 'N00' THEN '1' ELSE '2' END AS nation13s,
		CASE WHEN p08.nationality IS NULL THEN NULL WHEN p08.nationality = 'N00' THEN '1' ELSE '2' END AS nation08s,
		
		p20.birth_province AS bprov20,
		p19.birth_province AS bprov19,
		p13.birth_province AS bprov13,
		p08.birth_province AS bprov08,
		
		p20.first_enrollment_province AS feprov20,
		p19.first_enrollment_province AS feprov19,
		p13.first_enrollment_province AS feprov13,
		p08.first_enrollment_province AS feprov08,
		
		p20.habitual_residence AS res20,
		p19.habitual_residence AS res19,
		p13.habitual_residence AS res13,
		p08.habitual_residence AS res08,
		CASE WHEN p20.birth_country IS NULL THEN NULL WHEN p20.birth_country = 'N00' THEN '1' ELSE '2' END AS bcount20s,
		CASE WHEN p19.birth_country IS NULL THEN NULL WHEN p19.birth_country = 'N00' THEN '1' ELSE '2' END AS bcount19s,
		CASE WHEN p13.birth_country IS NULL THEN NULL WHEN p13.birth_country = 'N00' THEN '1' ELSE '2' END AS bcount13s,
		CASE WHEN p08.birth_country IS NULL THEN NULL WHEN p08.birth_country = 'N00' THEN '1' ELSE '2' END AS bcount08s,

		CASE WHEN p20.education_level IS NULL THEN NULL WHEN p20.education_level >= 44 AND p20.education_level <= 48 THEN '1' ELSE '2' END AS edu20,
		CASE WHEN p19.education_level IS NULL THEN NULL WHEN p19.education_level >= 44 AND p19.education_level <= 48 THEN '1' ELSE '2' END AS edu19,
		CASE WHEN p13.education_level IS NULL THEN NULL WHEN p13.education_level >= 44 AND p13.education_level <= 48 THEN '1' ELSE '2' END AS edu13,
		CASE WHEN p08.education_level IS NULL THEN NULL WHEN p08.education_level >= 44 AND p08.education_level <= 48 THEN '1' ELSE '2' END AS edu08
	FROM person p20
		LEFT JOIN mcvl2013.person p19 ON p20.ipf = p19.ipf
		LEFT JOIN mcvl2013.person p13 ON p20.ipf = p13.ipf
		LEFT JOIN mcvl2008.person p08 ON p20.ipf = p08.ipf
), weird AS(
	SELECT * 
	FROM persons
	WHERE age19 IS NOT NULL AND age13 IS NULL AND age08 IS NOT NULL
), sample_persons AS(
	SELECT s.* 
	FROM persons s 
	LEFT JOIN weird w ON s.ipf = w.ipf
	WHERE w.ipf IS NULL
), tax19 AS(
	SELECT DISTINCT t.ipf, t.family_status AS family19,
		progeny_under3 AS pro319, 
		progeny_total AS prot19, --selected 
		ancestors_75 AS anc7519, 
		ancestors_total AS anct19, --selected
		(disabled_progeny_33_65+disabled_progeny_over_65) AS dpro19,--calc
		(disabled_ancestors_33_65+disabled_ancestors_over_65) AS danc19,--calc
		(sum(monetary_retribution_noil)+sum(monetary_retribution_il)) AS money19
	FROM sample_persons p
		LEFT JOIN tax_data t ON p.ipf = t.ipf -- Historical note: GET MAX money
	GROUP BY t.ipf
), tax13 AS(
	SELECT DISTINCT t.ipf, t.family_status AS family13,
		progeny_under3 AS pro313, 
		progeny_total AS prot13, --selected 
		ancestors_75 AS anc7513, 
		ancestors_total AS anct13, --selected
		(disabled_progeny_33_65+disabled_progeny_over_65) AS dpro13,--calc
		(disabled_ancestors_33_65+disabled_ancestors_over_65) AS danc13,--calc
		sum(monetary_retribution) AS money13
	FROM sample_persons p
		LEFT JOIN mcvl2013.tax_data t ON p.ipf = t.ipf
	GROUP BY t.ipf
), tax08 AS(
	SELECT DISTINCT t.ipf, t.family_status AS family08,
		progeny_under3 AS pro308, 
		progeny_total AS prot08, --selected 
		ancestors_75 AS anc7508, 
		ancestors_total AS anct08, --selected
		(disabled_progeny_33_65+disabled_progeny_over_65) AS dpro08,--calc
		(disabled_ancestors_33_65+disabled_ancestors_over_65) AS danc08,--calc
		sum(monetary_retribution) AS money08
	FROM sample_persons p
		LEFT JOIN mcvl2008.tax_data t ON p.ipf = t.ipf
	GROUP BY t.ipf
), delimited19 AS(
	SELECT ipf, contribution_regime, cc_activity_cnae2009,job_contract_type,cc_address,
		CASE WHEN part_time_coefficient = 0 THEN 100.0 ELSE part_time_coefficient END AS partime, -- Historical note: change this in DDL?
		CASE 
			WHEN real_date_start_enrollment <= '2019-01-01 00:00:00.000' THEN '2019-01-01 00:00:00.000'
		ELSE real_date_start_enrollment
		END AS delimited_start,
		CASE 
			WHEN real_date_end_enrollment >= '2019-12-31 00:00:00.000' THEN '2019-12-31 00:00:00.000'
		ELSE real_date_end_enrollment
		END AS delimited_end
	FROM enrollment	
	WHERE real_date_end_enrollment >= '2019-01-01 00:00:00.000' AND cc_relationship_type == '000' --Descartamos las altas por desempleo, programas de formación, etc
		--AND contribution_regime <= '0150' -- Historical note: Filtrado por grupo de cotización?
) ,ranked19 AS(--Select those contracts with longer duration.
	SELECT *, max(CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS top1
	FROM delimited19
	GROUP by ipf, contribution_regime
), grouped19 AS(
	SELECT ipf, contribution_regime, delimited_start,delimited_end,cc_address,
		CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS selfemployed19,
		CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS otheremployed19,

		CASE WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
										'049','050','059','060','061','062','066','067','068','069','070','071','080',
										'086','088','100','101','109','130','131','139','141','150','151','152','153',
										'154','155','156','157') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS permanent19,
		CASE WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
										'049','050','059','060','061','062','066','067','068','069','070','071','080',
										'086','088','100','101','109','130','131','139','141','150','151','152','153',
										'154','155','156','157') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS temporary19,
		
		CASE WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS transport19,
		CASE WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS hostelry19,
		CASE WHEN cc_activity_cnae2009 IN ('771','791','799','823') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS services19,
		CASE WHEN cc_activity_cnae2009 IN ('900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS entertainment19,
		CASE WHEN cc_activity_cnae2009 IN ('491','493','501','511','522',
											'551','552','553','559','561','562','563',
											'771','791','799','823',
											'900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS tourism19,
		CASE WHEN cc_activity_cnae2009 NOT IN ('491','493','501','511','522',
												'551','552','553','559','561','562','563',
												'771','791','799','823',
												'900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS other19
	FROM ranked19
	GROUP by ipf, contribution_regime
), report19 AS(
	SELECT ipf, sum(selfemployed19) AS selfemployed19, sum(otheremployed19) AS otheremployed19,  
		sum(permanent19) AS permanent19, sum(temporary19) AS temporary19,  
		sum(transport19) AS transport19, sum(hostelry19) AS hostelry19, sum(services19) AS services19, sum(entertainment19) AS entertainment19, 
		sum(tourism19) AS tourism19, sum(other19) AS other19
	FROM grouped19
	GROUP BY ipf
), delimited13 AS(
	SELECT ipf, contribution_regime, cc_activity_cnae2009,job_contract_type,cc_address,
		CASE WHEN part_time_coefficient = 0 THEN 100.0 ELSE part_time_coefficient END AS partime, -- Historical note: change this in DDL?
		CASE 
			WHEN real_date_start_enrollment <= '2013-01-01 00:00:00.000' THEN '2013-01-01 00:00:00.000'
		ELSE real_date_start_enrollment
		END AS delimited_start,
		CASE 
			WHEN real_date_end_enrollment >= '2013-12-31 00:00:00.000' THEN '2013-12-31 00:00:00.000'
		ELSE real_date_end_enrollment
		END AS delimited_end
	FROM enrollment
	WHERE real_date_end_enrollment >= '2013-01-01 00:00:00.000' 
		AND real_date_start_enrollment NOT BETWEEN '2013-12-31 00:00:00.000' AND '2099-12-31 00:00:00.000' 
		AND cc_relationship_type == '000' --Descartamos las altas por desempleo, programas de formación, etc
		--AND contribution_regime <= '0150' -- Historical note: Filtrado por grupo de cotización?
), ranked13 AS(
	SELECT *, max(CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS top1
	FROM delimited13
	GROUP by ipf, contribution_regime
), grouped13 AS(
	SELECT ipf, contribution_regime, delimited_start,delimited_end,cc_address,
		CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS selfemployed13,
		CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS otheremployed13,
		
		CASE WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
										'049','050','059','060','061','062','066','067','068','069','070','071','080',
										'086','088','100','101','109','130','131','139','141','150','151','152','153',
										'154','155','156','157') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS permanent13,
		CASE WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
										'049','050','059','060','061','062','066','067','068','069','070','071','080',
										'086','088','100','101','109','130','131','139','141','150','151','152','153',
										'154','155','156','157') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS temporary13,
		
		CASE WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS transport13,
		CASE WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS hostelry13,
		CASE WHEN cc_activity_cnae2009 IN ('771','791','799','823') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS services13,
		CASE WHEN cc_activity_cnae2009 IN ('900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS entertainment13,
		CASE WHEN cc_activity_cnae2009 IN ('491','493','501','511','522',
											'551','552','553','559','561','562','563',
											'771','791','799','823',
											'900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS tourism13,
		CASE WHEN cc_activity_cnae2009 NOT IN ('491','493','501','511','522',
												'551','552','553','559','561','562','563',
												'771','791','799','823',
												'900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS other13		
	FROM ranked13
	GROUP by ipf, contribution_regime
), report13 AS(
	SELECT ipf, sum(selfemployed13) AS selfemployed13, sum(otheremployed13) AS otheremployed13, 
		sum(permanent13) AS permanent13, sum(temporary13) AS temporary13,  
		sum(transport13) AS transport13, sum(hostelry13) AS hostelry13, sum(services13) AS services13, sum(entertainment13) AS entertainment13, 
		sum(tourism13) AS tourism13, sum(other13) AS other13
	FROM grouped13
	GROUP BY ipf
), delimited08 AS(
	SELECT ipf, contribution_regime, cc_activity_cnae2009,job_contract_type,cc_address,
		CASE WHEN part_time_coefficient = 0 THEN 100.0 ELSE part_time_coefficient END AS partime, -- Historical note: change this in DDL?
		CASE 
			WHEN real_date_start_enrollment <= '2008-01-01 00:00:00.000' THEN '2008-01-01 00:00:00.000'
		ELSE real_date_start_enrollment
		END AS delimited_start,
		CASE 
			WHEN real_date_end_enrollment >= '2008-12-31 00:00:00.000' THEN '2008-12-31 00:00:00.000'
		ELSE real_date_end_enrollment
		END AS delimited_end
	FROM enrollment
	WHERE real_date_end_enrollment >= '2008-01-01 00:00:00.000' 
		AND real_date_start_enrollment NOT BETWEEN '2008-12-31 00:00:00.000' AND '2099-12-31 00:00:00.000' 
		AND cc_relationship_type == '000' --Descartamos las altas por desempleo, programas de formación, etc
		--AND contribution_regime <= '0150' -- Historical note: Filtrado por grupo de cotización?
), ranked08 AS(
	SELECT *, max(CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS top1
	FROM delimited08
	GROUP by ipf, contribution_regime
), grouped08 AS(
	SELECT ipf, contribution_regime, delimited_start,delimited_end,cc_address,
		CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS selfemployed08,
		CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS otheremployed08,
		
		CASE WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
										'049','050','059','060','061','062','066','067','068','069','070','071','080',
										'086','088','100','101','109','130','131','139','141','150','151','152','153',
										'154','155','156','157') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS permanent08,
		CASE WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
										'049','050','059','060','061','062','066','067','068','069','070','071','080',
										'086','088','100','101','109','130','131','139','141','150','151','152','153',
										'154','155','156','157') 
			THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)
		ELSE 0 
		END AS temporary08,
		
		CASE WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS transport08,
		CASE WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS hostelry08,
		CASE WHEN cc_activity_cnae2009 IN ('771','791','799','823') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS services08,
		CASE WHEN cc_activity_cnae2009 IN ('900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS entertainment08,
		CASE WHEN cc_activity_cnae2009 IN ('491','493','501','511','522',
											'551','552','553','559','561','562','563',
											'771','791','799','823',
											'900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS tourism08,
		CASE WHEN cc_activity_cnae2009 NOT IN ('491','493','501','511','522',
												'551','552','553','559','561','562','563',
												'771','791','799','823',
												'900','910','932') THEN CAST(sum(julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER) ELSE 0 END AS other08
		
	FROM ranked08
	GROUP by ipf, contribution_regime
), report08 AS(
	SELECT ipf, sum(selfemployed08) AS selfemployed08, sum(otheremployed08) AS otheremployed08,
		sum(permanent08) AS permanent08, sum(temporary08) AS temporary08,
		sum(transport08) AS transport08, sum(hostelry08) AS hostelry08, sum(services08) AS services08, sum(entertainment08) AS entertainment08, 
		sum(tourism08) AS tourism08, sum(other08) AS other08
	FROM grouped08
	GROUP BY ipf
), bcnc19 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS bcnc19
	FROM delimited19
	WHERE cc_address IN ('08019')
	GROUP BY ipf
),bmac19 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS bmac19
	FROM delimited19
	WHERE cc_address IN ('08015','08904','08252','08020',
					'08054','08056','08266','08068','08072',
					'08073','08077','08089','08101','08123',
					'08125','08126','08157','08905','08158',
					'08169','08180','08194','08196','08200',
					'08204','08205','08211','08217','08221',
					'08263','08244','08245','08282','08289',
					'08301') AND 
		cc_address NOT IN ('08019') --rest of AMB
	GROUP BY ipf
), provc19 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS provc19
	FROM delimited19
	WHERE substr(cc_address, 1, 2) IN ('08') AND  
		cc_address NOT IN ('08015','08904','08252','08019','08020',
					'08054','08056','08266','08068','08072',
					'08073','08077','08089','08101','08123',
					'08125','08126','08157','08905','08158',
					'08169','08180','08194','08196','08200',
					'08204','08205','08211','08217','08221',
					'08263','08244','08245','08282','08289',
					'08301')
	GROUP BY ipf
), catc19 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS catc19
	FROM delimited19
	WHERE substr(cc_address, 1, 2) IN ('17','25','43')
	GROUP BY ipf
), espc19 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS espc19
	FROM delimited19
	WHERE substr(cc_address, 1, 2) NOT IN ('08','17','25','43')
	GROUP BY ipf
), bcnc13 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS bcnc13
	FROM delimited13
	WHERE cc_address IN ('08019')
	GROUP BY ipf
), bmac13 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS bmac13
	FROM delimited13
	WHERE cc_address IN ('08015','08904','08252','08020',
					'08054','08056','08266','08068','08072',
					'08073','08077','08089','08101','08123',
					'08125','08126','08157','08905','08158',
					'08169','08180','08194','08196','08200',
					'08204','08205','08211','08217','08221',
					'08263','08244','08245','08282','08289',
					'08301') AND 
		cc_address NOT IN ('08019') --rest of AMB
	GROUP BY ipf
), provc13 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS provc13
	FROM delimited13
	WHERE substr(cc_address, 1, 2) IN ('08') AND  
		cc_address NOT IN ('08015','08904','08252','08019','08020',
					'08054','08056','08266','08068','08072',
					'08073','08077','08089','08101','08123',
					'08125','08126','08157','08905','08158',
					'08169','08180','08194','08196','08200',
					'08204','08205','08211','08217','08221',
					'08263','08244','08245','08282','08289',
					'08301')
	GROUP BY ipf
), catc13 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS catc13
	FROM delimited13
	WHERE substr(cc_address, 1, 2) IN ('17','25','43')
	GROUP BY ipf
), espc13 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS espc13
	FROM delimited13
	WHERE substr(cc_address, 1, 2) NOT IN ('08','17','25','43')
	GROUP BY ipf
), bcnc08 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS bcnc08
	FROM delimited08
	WHERE cc_address IN ('08019')
	GROUP BY ipf
), bmac08 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS bmac08
	FROM delimited08
	WHERE cc_address IN ('08015','08904','08252','08020',
					'08054','08056','08266','08068','08072',
					'08073','08077','08089','08101','08123',
					'08125','08126','08157','08905','08158',
					'08169','08180','08194','08196','08200',
					'08204','08205','08211','08217','08221',
					'08263','08244','08245','08282','08289',
					'08301') AND 
		cc_address NOT IN ('08019') --rest of AMB
	GROUP BY ipf
), provc08 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS provc08
	FROM delimited08
	WHERE substr(cc_address, 1, 2) IN ('08') AND  
		cc_address NOT IN ('08015','08904','08252','08019','08020',
					'08054','08056','08266','08068','08072',
					'08073','08077','08089','08101','08123',
					'08125','08126','08157','08905','08158',
					'08169','08180','08194','08196','08200',
					'08204','08205','08211','08217','08221',
					'08263','08244','08245','08282','08289',
					'08301')
	GROUP BY ipf
), catc08 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS catc08
	FROM delimited08
	WHERE substr(cc_address, 1, 2) IN ('17','25','43')
	GROUP BY ipf
), espc08 AS(
	SELECT ipf, (CAST((julianday(delimited_end) - julianday(delimited_start))+1 * partime/100 AS INTEGER)) AS espc08
	FROM delimited08
	WHERE substr(cc_address, 1, 2) NOT IN ('08','17','25','43')
	GROUP BY ipf
), enrollments19 AS(
	SELECT ipf, COUNT(real_date_end_enrollment ) AS enrollments19
	FROM enrollment
	WHERE real_date_end_enrollment >= '2019-01-01 00:00:00.000' AND cc_relationship_type == '000' --Descartamos las altas por desempleo, programas de formación, etc
	GROUP BY ipf
), enrollments13 AS(
	SELECT ipf, COUNT(real_date_end_enrollment ) AS enrollments13
	FROM enrollment
	WHERE real_date_end_enrollment >= '2013-01-01 00:00:00.000'
		AND real_date_start_enrollment NOT BETWEEN '2013-12-31 00:00:00.000' AND '2099-12-31 00:00:00.000' 
		AND cc_relationship_type == '000' --Descartamos las altas por desempleo, programas de formación, etc	GROUP BY ipf
	GROUP BY ipf
), enrollments08 AS(
	SELECT ipf, COUNT(real_date_end_enrollment ) AS enrollments08
	FROM enrollment
	WHERE real_date_end_enrollment >= '2008-01-01 00:00:00.000' 
		AND real_date_start_enrollment NOT BETWEEN '2008-12-31 00:00:00.000' AND '2099-12-31 00:00:00.000' 
		AND cc_relationship_type == '000' --Descartamos las altas por desempleo, programas de formación, etc
	GROUP BY ipf
)

SELECT p.*, 
	t19.family19,t19.pro319,t19.prot19,t19.anc7519,t19.anct19,t19.dpro19,t19.danc19,t19.money19,
	t13.family13,t13.pro313,t13.prot13,t13.anc7513,t13.anct13,t13.dpro13,t13.danc13,t13.money13,
	t08.family08,t08.pro308,t08.prot08,t08.anc7508,t08.anct08,t08.dpro08,t08.danc08,t08.money08,
	selfemployed19, otheremployed19, permanent19, temporary19, transport19, hostelry19, services19, entertainment19, tourism19, other19,
	selfemployed13, otheremployed13, permanent13, temporary13, transport13, hostelry13, services13, entertainment13, tourism13, other13,
	selfemployed08, otheremployed08, permanent08, temporary08, transport08, hostelry08, services08, entertainment08, tourism08, other08,
	bcnc19, bmac19, provc19, catc19, espc19,
	bcnc13, bmac13, provc13, catc13, espc13,
	bcnc08, bmac08, provc08, catc08, espc08,
	enrollments19,enrollments13,enrollments08

FROM sample_persons AS p
	LEFT JOIN tax19 t19 ON p.ipf=t19.ipf
	LEFT JOIN tax13 t13 ON p.ipf=t13.ipf
	LEFT JOIN tax08 t08 ON p.ipf=t08.ipf
	LEFT JOIN report19 r19 ON p.ipf = r19.ipf
	LEFT JOIN report13 r13 ON p.ipf = r13.ipf
	LEFT JOIN report08 r08 ON p.ipf = r08.ipf
	
	LEFT JOIN bcnc19 ON p.ipf=bcnc19.ipf
	LEFT JOIN bmac19 ON p.ipf=bmac19.ipf
	LEFT JOIN provc19 ON p.ipf=provc19.ipf
	LEFT JOIN catc19 ON p.ipf=catc19.ipf
	LEFT JOIN espc19 ON p.ipf=espc19.ipf

	LEFT JOIN bcnc13 ON p.ipf=bcnc13.ipf
	LEFT JOIN bmac13 ON p.ipf=bmac13.ipf
	LEFT JOIN provc13 ON p.ipf=provc13.ipf
	LEFT JOIN catc13 ON p.ipf=catc13.ipf
	LEFT JOIN espc13 ON p.ipf=espc13.ipf

	LEFT JOIN bcnc08 ON p.ipf=bcnc08.ipf
	LEFT JOIN bmac08 ON p.ipf=bmac08.ipf
	LEFT JOIN provc08 ON p.ipf=provc08.ipf
	LEFT JOIN catc08 ON p.ipf=catc08.ipf
	LEFT JOIN espc08 ON p.ipf=espc08.ipf
	
	LEFT JOIN enrollments19 en19 ON p.ipf=en19.ipf
	LEFT JOIN enrollments13 en13 ON p.ipf=en13.ipf
	LEFT JOIN enrollments08 en08 ON p.ipf=en08.ipf;
