CREATE MATERIALIZED VIEW sample_areas AS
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
    WHERE 
        e.real_date_end_enrollment >= '2021-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), 
delimited19 AS (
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
    WHERE 
        e.real_date_end_enrollment >= '2019-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
),
delimited13 AS (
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
    WHERE 
        e.real_date_end_enrollment >= '2013-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
),
delimited08 AS (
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
    WHERE 
        e.real_date_end_enrollment >= '2008-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
),
bcnc21 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bcnc21
    FROM delimited21
    WHERE cc_address = '08019'
    GROUP BY ipf,delimited_end,delimited_start,partime
),
bmac21 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bmac21
    FROM delimited21
    WHERE cc_address IN ('08015','08904','08252','08020',
                        '08054','08056','08266','08068','08072',
                        '08073','08077','08089','08101','08123',
                        '08125','08126','08157','08905','08158',
                        '08169','08180','08194','08196','08200',
                        '08204','08205','08211','08217','08221',
                        '08263','08244','08245','08282','08289',
                        '08301') AND 
          cc_address != '08019' -- Exclude specific code for AMB outside Barcelona
    GROUP BY ipf,delimited_end,delimited_start,partime
),
provc21 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS provc21
    FROM delimited21
    WHERE LEFT(cc_address, 2) = '08' AND  
          cc_address NOT IN ('08015','08904','08252','08019','08020',
                            '08054','08056','08266','08068','08072',
                            '08073','08077','08089','08101','08123',
                            '08125','08126','08157','08905','08158',
                            '08169','08180','08194','08196','08200',
                            '08204','08205','08211','08217','08221',
                            '08263','08244','08245','08282','08289',
                            '08301')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
catc21 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS catc21
    FROM delimited21
    WHERE LEFT(cc_address, 2) IN ('17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
espc21 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS espc21
    FROM delimited21
    WHERE LEFT(cc_address, 2) NOT IN ('08','17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
), bcnc19 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bcnc19
    FROM delimited19
    WHERE cc_address = '08019'
    GROUP BY ipf,delimited_end,delimited_start,partime
),
bmac19 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bmac19
    FROM delimited19
    WHERE cc_address IN ('08015','08904','08252','08020',
                        '08054','08056','08266','08068','08072',
                        '08073','08077','08089','08101','08123',
                        '08125','08126','08157','08905','08158',
                        '08169','08180','08194','08196','08200',
                        '08204','08205','08211','08217','08221',
                        '08263','08244','08245','08282','08289',
                        '08301') AND 
          cc_address != '08019' -- Exclude specific code for AMB outside Barcelona
    GROUP BY ipf,delimited_end,delimited_start,partime
),
provc19 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS provc19
    FROM delimited19
    WHERE LEFT(cc_address, 2) = '08' AND  
          cc_address NOT IN ('08015','08904','08252','08019','08020',
                            '08054','08056','08266','08068','08072',
                            '08073','08077','08089','08101','08123',
                            '08125','08126','08157','08905','08158',
                            '08169','08180','08194','08196','08200',
                            '08204','08205','08211','08217','08221',
                            '08263','08244','08245','08282','08289',
                            '08301')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
catc19 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS catc19
    FROM delimited19
    WHERE LEFT(cc_address, 2) IN ('17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
espc19 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS espc19
    FROM delimited19
    WHERE LEFT(cc_address, 2) NOT IN ('08','17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
bcnc13 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bcnc13
    FROM delimited13
    WHERE cc_address = '08019'
    GROUP BY ipf,delimited_end,delimited_start,partime
),
bmac13 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bmac13
    FROM delimited13
    WHERE cc_address IN ('08015','08904','08252','08020',
                        '08054','08056','08266','08068','08072',
                        '08073','08077','08089','08101','08123',
                        '08125','08126','08157','08905','08158',
                        '08169','08180','08194','08196','08200',
                        '08204','08205','08211','08217','08221',
                        '08263','08244','08245','08282','08289',
                        '08301') AND 
          cc_address != '08019' -- Exclude specific code for AMB outside Barcelona
    GROUP BY ipf,delimited_end,delimited_start,partime
),
provc13 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS provc13
    FROM delimited13
    WHERE LEFT(cc_address, 2) = '08' AND  
          cc_address NOT IN ('08015','08904','08252','08019','08020',
                            '08054','08056','08266','08068','08072',
                            '08073','08077','08089','08101','08123',
                            '08125','08126','08157','08905','08158',
                            '08169','08180','08194','08196','08200',
                            '08204','08205','08211','08217','08221',
                            '08263','08244','08245','08282','08289',
                            '08301')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
catc13 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS catc13
    FROM delimited13
    WHERE LEFT(cc_address, 2) IN ('17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
espc13 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS espc13
    FROM delimited13
    WHERE LEFT(cc_address, 2) NOT IN ('08','17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
bcnc08 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bcnc08
    FROM delimited08
    WHERE cc_address = '08019'
    GROUP BY ipf,delimited_end,delimited_start,partime
),
bmac08 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS bmac08
    FROM delimited08
    WHERE cc_address IN ('08015','08904','08252','08020',
                        '08054','08056','08266','08068','08072',
                        '08073','08077','08089','08101','08123',
                        '08125','08126','08157','08905','08158',
                        '08169','08180','08194','08196','08200',
                        '08204','08205','08211','08217','08221',
                        '08263','08244','08245','08282','08289',
                        '08301') AND 
          cc_address != '08019' -- Exclude specific code for AMB outside Barcelona
    GROUP BY ipf,delimited_end,delimited_start,partime
),
provc08 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS provc08
    FROM delimited08
    WHERE LEFT(cc_address, 2) = '08' AND  
          cc_address NOT IN ('08015','08904','08252','08019','08020',
                            '08054','08056','08266','08068','08072',
                            '08073','08077','08089','08101','08123',
                            '08125','08126','08157','08905','08158',
                            '08169','08180','08194','08196','08200',
                            '08204','08205','08211','08217','08221',
                            '08263','08244','08245','08282','08289',
                            '08301')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
catc08 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS catc08
    FROM delimited08
    WHERE LEFT(cc_address, 2) IN ('17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
espc08 AS (
    SELECT ipf, CAST(EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS INTEGER) * partime / 100 AS espc08
    FROM delimited08
    WHERE LEFT(cc_address, 2) NOT IN ('08','17','25','43')
    GROUP BY ipf,delimited_end,delimited_start,partime
),
final_aggregate AS (
    -- final_aggregate definition using JOINs on sample_persons and tax CTEs
    SELECT 
        p.ipf,
        bcnc21, bmac21, provc21, catc21, espc21,
	bcnc19, bmac19, provc19, catc19, espc19,
	bcnc13, bmac13, provc13, catc13, espc13,
	bcnc08, bmac08, provc08, catc08, espc08
    FROM 
        sample_persons p
	
		LEFT JOIN bcnc21 ON p.ipf=bcnc21.ipf
	LEFT JOIN bmac21 ON p.ipf=bmac21.ipf
	LEFT JOIN provc21 ON p.ipf=provc21.ipf
	LEFT JOIN catc21 ON p.ipf=catc21.ipf
	LEFT JOIN espc21 ON p.ipf=espc21.ipf
	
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
)
SELECT * FROM final_aggregate;




-- After creating the materialized view, create an index on the ipf column
CREATE INDEX ON sample_areas (ipf);


