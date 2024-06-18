CREATE MATERIALIZED VIEW sample_groups AS
WITH delimited21 AS (
    SELECT 
        e.ipf, 
        e.contribution_regime, 
        e.cc_activity_cnae2009,
        e.job_contract_type,
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2021-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2021-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl.enrollment e
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2021
        AND e.real_date_end_enrollment >= '2021-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), ranked21 AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY ipf ORDER BY (delimited_end - delimited_start) DESC) AS rn
    FROM delimited21
), grouped21 AS (
    SELECT 
        ipf, 
        MAX(contribution_regime) AS contribution_regime,
        MAX(cc_activity_cnae2009) AS cc_activity_cnae2009,
        MAX(job_contract_type) AS job_contract_type,
        MAX(cc_address) AS cc_address,
        MAX(partime) AS partime,
        MIN(delimited_start) AS delimited_start,
        MAX(delimited_end) AS delimited_end,
        SUM(CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS selfemployed21,
        SUM(CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS otheremployed21,
        SUM(CASE 
    WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                               '049','050','059','060','061','062','066','067','068','069','070','071','080',
                               '086','088','100','101','109','130','131','139','141','150','151','152','153',
                               '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 ELSE 0 END)::int AS permanent21,

SUM(CASE 
    WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                                   '049','050','059','060','061','062','066','067','068','069','070','071','080',
                                   '086','088','100','101','109','130','131','139','141','150','151','152','153',
                                   '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100
    ELSE 0 
END)::int AS temporary21,
	
/*SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS transport21,*/

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS hostelry21,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('771','791','799','823') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS services21,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('900','910','932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS entertainment21,
	
SUM(CASE 
    WHEN cc_activity_cnae2009 IN (--'491', '493', '501', '511', '522', 
                                  '551', '552', '553', '559', '561', '562', '563', 
                                  '771', '791', '799', '823', 
                                  '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS tourism21,

SUM(CASE 
    WHEN cc_activity_cnae2009 NOT IN (--'491', '493', '501', '511', '522', 
                                      '551', '552', '553', '559', '561', '562', '563', 
                                      '771', '791', '799', '823', 
                                      '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS other21


    FROM ranked21 WHERE rn = 1
    GROUP BY ipf
), delimited19 AS (
    SELECT 
        e.ipf, 
        e.contribution_regime, 
        e.cc_activity_cnae2009,
        e.job_contract_type,
        e.cc_address,
		COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2019-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2019-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl.enrollment e
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2019
        AND e.real_date_end_enrollment >= '2019-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), ranked19 AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY ipf ORDER BY (delimited_end - delimited_start) DESC) AS rn
    FROM delimited19
), grouped19 AS (
    SELECT 
        ipf, 
        MAX(contribution_regime) AS contribution_regime,
        MAX(cc_activity_cnae2009) AS cc_activity_cnae2009,
        MAX(job_contract_type) AS job_contract_type,
        MAX(cc_address) AS cc_address,
        MAX(partime) AS partime,
        MIN(delimited_start) AS delimited_start,
        MAX(delimited_end) AS delimited_end,
        SUM(CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS selfemployed19,
        SUM(CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS otheremployed19,
        SUM(CASE 
    WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                               '049','050','059','060','061','062','066','067','068','069','070','071','080',
                               '086','088','100','101','109','130','131','139','141','150','151','152','153',
                               '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 ELSE 0 END)::int AS permanent19,

SUM(CASE 
    WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                                   '049','050','059','060','061','062','066','067','068','069','070','071','080',
                                   '086','088','100','101','109','130','131','139','141','150','151','152','153',
                                   '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100
    ELSE 0 
END)::int AS temporary19,
	
/*SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS transport19,*/

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS hostelry19,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('771','791','799','823') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS services19,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('900','910','932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS entertainment19,
	
SUM(CASE 
    WHEN cc_activity_cnae2009 IN (--'491', '493', '501', '511', '522', 
                                  '551', '552', '553', '559', '561', '562', '563', 
                                  '771', '791', '799', '823', 
                                  '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS tourism19,

SUM(CASE 
    WHEN cc_activity_cnae2009 NOT IN (--'491', '493', '501', '511', '522', 
                                      '551', '552', '553', '559', '561', '562', '563', 
                                      '771', '791', '799', '823', 
                                      '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS other19


    FROM ranked19 WHERE rn = 1
    GROUP BY ipf
), delimited13 AS (
    SELECT 
        e.ipf, 
        e.contribution_regime, 
        e.cc_activity_cnae2009,
        e.job_contract_type,
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2013-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2013-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl.enrollment e
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2013
        AND e.real_date_end_enrollment >= '2013-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), ranked13 AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY ipf ORDER BY (delimited_end - delimited_start) DESC) AS rn
    FROM delimited13
), grouped13 AS (
    SELECT 
        ipf, 
        MAX(contribution_regime) AS contribution_regime,
        MAX(cc_activity_cnae2009) AS cc_activity_cnae2009,
        MAX(job_contract_type) AS job_contract_type,
        MAX(cc_address) AS cc_address,
        MAX(partime) AS partime,
        MIN(delimited_start) AS delimited_start,
        MAX(delimited_end) AS delimited_end,
        SUM(CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS selfemployed13,
        SUM(CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS otheremployed13,
        SUM(CASE 
    WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                               '049','050','059','060','061','062','066','067','068','069','070','071','080',
                               '086','088','100','101','109','130','131','139','141','150','151','152','153',
                               '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 ELSE 0 END)::int AS permanent13,

SUM(CASE 
    WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                                   '049','050','059','060','061','062','066','067','068','069','070','071','080',
                                   '086','088','100','101','109','130','131','139','141','150','151','152','153',
                                   '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100
    ELSE 0 
END)::int AS temporary13,
	
/*SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS transport13,*/

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS hostelry13,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('771','791','799','823') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS services13,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('900','910','932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS entertainment13,
	
SUM(CASE 
    WHEN cc_activity_cnae2009 IN (--'491', '493', '501', '511', '522', 
                                  '551', '552', '553', '559', '561', '562', '563', 
                                  '771', '791', '799', '823', 
                                  '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS tourism13,

SUM(CASE 
    WHEN cc_activity_cnae2009 NOT IN (--'491', '493', '501', '511', '522', 
                                      '551', '552', '553', '559', '561', '562', '563', 
                                      '771', '791', '799', '823', 
                                      '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS other13


    FROM ranked13 WHERE rn = 1
    GROUP BY ipf
), delimited08 AS (
    SELECT 
        e.ipf, 
        e.contribution_regime, 
        e.cc_activity_cnae2009,
        e.job_contract_type,
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2008-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2008-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl.enrollment e
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2009 -- So we can use the 2009 CNAE classification
        AND e.real_date_end_enrollment >= '2008-01-01'::timestamp 
		AND e.real_date_end_enrollment <= '2008-12-31'::timestamp --TENER EN CUENTA LOS INDEFINIDOS!!!!!!
        AND e.cc_relationship_type = '000'
), ranked08 AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY ipf ORDER BY (delimited_end - delimited_start) DESC) AS rn
    FROM delimited08
), grouped08 AS (
    SELECT 
        ipf, 
        MAX(contribution_regime) AS contribution_regime,
        MAX(cc_activity_cnae2009) AS cc_activity_cnae2009,
        MAX(job_contract_type) AS job_contract_type,
        MAX(cc_address) AS cc_address,
        MAX(partime) AS partime,
        MIN(delimited_start) AS delimited_start,
        MAX(delimited_end) AS delimited_end,
        SUM(CASE WHEN contribution_regime IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS selfemployed08,
        SUM(CASE WHEN contribution_regime NOT IN ('0521','0522','0531','0721','0722','0723','0740','0825','0831','0850') 
			THEN EXTRACT(day FROM (delimited_end - delimited_start)) + 1 * partime / 100.0 ELSE 0 END)::int AS otheremployed08,
        SUM(CASE 
    WHEN job_contract_type IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                               '049','050','059','060','061','062','066','067','068','069','070','071','080',
                               '086','088','100','101','109','130','131','139','141','150','151','152','153',
                               '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 ELSE 0 END)::int AS permanent08,

SUM(CASE 
    WHEN job_contract_type NOT IN ('001','009','020','035','040','041','042','043','044','045','046','047','048',
                                   '049','050','059','060','061','062','066','067','068','069','070','071','080',
                                   '086','088','100','101','109','130','131','139','141','150','151','152','153',
                                   '154','155','156','157') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100
    ELSE 0 
END)::int AS temporary08,
	
/*SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('491','493','501','511','522') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS transport08,*/

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('551','552','553','559','561','562','563') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS hostelry08,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('771','791','799','823') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS services08,

SUM(CASE 
    WHEN cc_activity_cnae2009 IN ('900','910','932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS entertainment08,
	
SUM(CASE 
    WHEN cc_activity_cnae2009 IN (--'491', '493', '501', '511', '522', 
                                  '551', '552', '553', '559', '561', '562', '563', 
                                  '771', '791', '799', '823', 
                                  '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS tourism08,

SUM(CASE 
    WHEN cc_activity_cnae2009 NOT IN (--'491', '493', '501', '511', '522', 
                                      '551', '552', '553', '559', '561', '562', '563', 
                                      '771', '791', '799', '823', 
                                      '900', '910', '932') 
    THEN EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 * partime / 100 
    ELSE 0 
END)::int AS other08


    FROM ranked08 WHERE rn = 1
    GROUP BY ipf
),
final_aggregate AS (
    -- final_aggregate definition using JOINs on sample_persons and tax CTEs
    SELECT 
        s.ipf,
        /*selfemployed21, otheremployed21, permanent21, temporary21, transport21, hostelry21, services21, entertainment21, tourism21, other21,
        selfemployed19, otheremployed19, permanent19, temporary19, transport19, hostelry19, services19, entertainment19, tourism19, other19,
		selfemployed13, otheremployed13, permanent13, temporary13, transport13, hostelry13, services13, entertainment13, tourism13, other13,
		selfemployed08, otheremployed08, permanent08, temporary08, transport08, hostelry08, services08, entertainment08, tourism08, other08*/
		selfemployed21, otheremployed21, permanent21, temporary21, hostelry21, services21, entertainment21, tourism21, other21,
        selfemployed19, otheremployed19, permanent19, temporary19, hostelry19, services19, entertainment19, tourism19, other19,
		selfemployed13, otheremployed13, permanent13, temporary13, hostelry13, services13, entertainment13, tourism13, other13,
		selfemployed08, otheremployed08, permanent08, temporary08, hostelry08, services08, entertainment08, tourism08, other08
    FROM 
        sample_persons s
        LEFT JOIN grouped21 r21 ON s.ipf = r21.ipf
        LEFT JOIN grouped19 r19 ON s.ipf = r19.ipf
	LEFT JOIN grouped13 r13 ON s.ipf = r13.ipf
	LEFT JOIN grouped08 r08 ON s.ipf = r08.ipf
)
SELECT * FROM final_aggregate;


-- After creating the materialized view, create an index on the ipf column
CREATE INDEX ON sample_groups (ipf);

