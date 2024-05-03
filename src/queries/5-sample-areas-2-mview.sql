
--DROP MATERIALIZED VIEW IF EXISTS sample_areas;

CREATE MATERIALIZED VIEW sample_areas AS

WITH delimited21 AS (
    SELECT 
        e.ipf, 
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2021-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2021-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl2021.enrollment e
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE 
        e.real_date_end_enrollment >= '2021-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
),
-- Perform calculations conditionally in one pass
area_calculations_21 AS (
    SELECT
        ipf,
        ROUND(LEAST(SUM(CASE WHEN cc_address = '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bcnc21,
        ROUND(LEAST(SUM(CASE WHEN cc_address IN ('08015','08904','08252','08020','08054','08056','08266','08068','08072',
                                           '08073','08077','08089','08101','08123','08125','08126','08157','08905',
                                           '08158','08169','08180','08194','08196','08200','08204','08205','08211',
                                           '08217','08221','08263','08244','08245','08282','08289','08301')
                     AND cc_address != '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bmac21,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) = '08' AND cc_address NOT IN ('08015','08904','08252','08019','08020',
                                                                              '08054','08056','08266','08068','08072',
                                                                              '08073','08077','08089','08101','08123',
                                                                              '08125','08126','08157','08905','08158',
                                                                              '08169','08180','08194','08196','08200',
                                                                              '08204','08205','08211','08217','08221',
                                                                              '08263','08244','08245','08282','08289','08301') 
                 THEN days_active * partime / 100 ELSE 0 END), 365)) AS provc21,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) IN ('17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS catc21,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) NOT IN ('08','17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS espc21
    FROM delimited21
    CROSS JOIN LATERAL (SELECT EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS days_active) calc
    GROUP BY ipf
), delimited19 AS (
    SELECT 
        e.ipf, 
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2019-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2019-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl2019.enrollment e  -- Ensure to reference the correct table or dataset for 2019
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE 
        e.real_date_end_enrollment >= '2019-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), area_calculations_19 AS (
    SELECT
        ipf,
        ROUND(LEAST(SUM(CASE WHEN cc_address = '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bcnc19,
        ROUND(LEAST(SUM(CASE WHEN cc_address IN ('08015','08904','08252','08020','08054','08056','08266','08068','08072',
                                           '08073','08077','08089','08101','08123','08125','08126','08157','08905',
                                           '08158','08169','08180','08194','08196','08200','08204','08205','08211',
                                           '08217','08221','08263','08244','08245','08282','08289','08301')
                     AND cc_address != '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bmac19,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) = '08' AND cc_address NOT IN ('08015','08904','08252','08019','08020',
                                                                              '08054','08056','08266','08068','08072',
                                                                              '08073','08077','08089','08101','08123',
                                                                              '08125','08126','08157','08905','08158',
                                                                              '08169','08180','08194','08196','08200',
                                                                              '08204','08205','08211','08217','08221',
                                                                              '08263','08244','08245','08282','08289','08301') 
                 THEN days_active * partime / 100 ELSE 0 END), 365)) AS provc19,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) IN ('17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS catc19,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) NOT IN ('08','17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS espc19
    FROM delimited19
    CROSS JOIN LATERAL (SELECT EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS days_active) calc
    GROUP BY ipf
), delimited13 AS (
    SELECT 
        e.ipf, 
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2013-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2013-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl2013.enrollment e  -- Adjust this to match the correct data source for 2013
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE 
        e.real_date_end_enrollment >= '2013-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), area_calculations_13 AS (
    SELECT
        ipf,
        ROUND(LEAST(SUM(CASE WHEN cc_address = '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bcnc13,
        ROUND(LEAST(SUM(CASE WHEN cc_address IN ('08015','08904','08252','08020','08054','08056','08266','08068','08072',
                                           '08073','08077','08089','08101','08123','08125','08126','08157','08905',
                                           '08158','08169','08180','08194','08196','08200','08204','08205','08211',
                                           '08217','08221','08263','08244','08245','08282','08289','08301')
                     AND cc_address != '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bmac13,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) = '08' AND cc_address NOT IN ('08015','08904','08252','08019','08020',
                                                                              '08054','08056','08266','08068','08072',
                                                                              '08073','08077','08089','08101','08123',
                                                                              '08125','08126','08157','08905','08158',
                                                                              '08169','08180','08194','08196','08200',
                                                                              '08204','08205','08211','08217','08221',
                                                                              '08263','08244','08245','08282','08289','08301') 
                 THEN days_active * partime / 100 ELSE 0 END), 365)) AS provc13,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) IN ('17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS catc13,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) NOT IN ('08','17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS espc13
    FROM delimited13
    CROSS JOIN LATERAL (SELECT EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS days_active) calc
    GROUP BY ipf
), delimited08 AS (
    SELECT 
        e.ipf, 
        e.cc_address,
        COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) AS partime,
        GREATEST(e.real_date_start_enrollment, '2008-01-01'::timestamp) AS delimited_start,
        LEAST(e.real_date_end_enrollment, '2008-12-31'::timestamp) AS delimited_end
    FROM 
        mcvl2008.enrollment e  -- Ensure to reference the correct table or dataset for 2008
    INNER JOIN 
        sample_persons sp ON e.ipf = sp.ipf
    WHERE 
        e.real_date_end_enrollment >= '2008-01-01'::timestamp 
        AND e.cc_relationship_type = '000'
), area_calculations_08 AS (
    SELECT
        ipf,
        ROUND(LEAST(SUM(CASE WHEN cc_address = '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bcnc08,
        ROUND(LEAST(SUM(CASE WHEN cc_address IN ('08015','08904','08252','08020','08054','08056','08266','08068','08072',
                                           '08073','08077','08089','08101','08123','08125','08126','08157','08905',
                                           '08158','08169','08180','08194','08196','08200','08204','08205','08211',
                                           '08217','08221','08263','08244','08245','08282','08289','08301')
                     AND cc_address != '08019' THEN days_active * partime / 100 ELSE 0 END), 365)) AS bmac08,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) = '08' AND cc_address NOT IN ('08015','08904','08252','08019','08020',
                                                                              '08054','08056','08266','08068','08072',
                                                                              '08073','08077','08089','08101','08123',
                                                                              '08125','08126','08157','08905','08158',
                                                                              '08169','08180','08194','08196','08200',
                                                                              '08204','08205','08211','08217','08221',
                                                                              '08263','08244','08245','08282','08289','08301') 
                 THEN days_active * partime / 100 ELSE 0 END), 365)) AS provc08,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) IN ('17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS catc08,
        ROUND(LEAST(SUM(CASE WHEN LEFT(cc_address, 2) NOT IN ('08','17','25','43') THEN days_active * partime / 100 ELSE 0 END), 365)) AS espc08
    FROM delimited08
    CROSS JOIN LATERAL (SELECT EXTRACT(DAY FROM (delimited_end - delimited_start)) + 1 AS days_active) calc
    GROUP BY ipf
), final_aggregate AS (
    SELECT
        sp.ipf,
        ac21.bcnc21 AS bcnc21,
        ac21.bmac21 AS bmac21,
        ac21.provc21 AS provc21,
        ac21.catc21 AS catc21,
        ac21.espc21 AS espc21,
        ac19.bcnc19 AS bcnc19,
        ac19.bmac19 AS bmac19,
        ac19.provc19 AS provc19,
        ac19.catc19 AS catc19,
        ac19.espc19 AS espc19,
        ac13.bcnc13 AS bcnc13,
        ac13.bmac13 AS bmac13,
        ac13.provc13 AS provc13,
        ac13.catc13 AS catc13,
        ac13.espc13 AS espc13,
        ac08.bcnc08 AS bcnc08,
        ac08.bmac08 AS bmac08,
        ac08.provc08 AS provc08,
        ac08.catc08 AS catc08,
        ac08.espc08 AS espc08

    FROM
        sample_persons sp
    LEFT JOIN area_calculations_08 ac08 ON sp.ipf = ac08.ipf
    LEFT JOIN area_calculations_13 ac13 ON sp.ipf = ac13.ipf
    LEFT JOIN area_calculations_19 ac19 ON sp.ipf = ac19.ipf
    LEFT JOIN area_calculations_21 ac21 ON sp.ipf = ac21.ipf
)

-- Select all from final_aggregate
SELECT * FROM final_aggregate;


-- After creating the materialized view, create an index on the ipf column
CREATE INDEX ON sample_areas (ipf);
