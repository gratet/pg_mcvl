CREATE MATERIALIZED VIEW sample_areas AS
WITH amb_codes AS (
    SELECT ARRAY[
        '08015','08904','08252','08020','08054','08056','08266','08068','08072',
        '08073','08077','08089','08101','08123','08125','08126','08157','08905',
        '08158','08169','08180','08194','08196','08200','08204','08205','08211',
        '08217','08221','08263','08244','08245','08282','08289','08301'
    ]::text[] AS codes
),
delimited21 AS (
    SELECT
        e.ipf,
        e.cc_address,
        (EXTRACT(EPOCH FROM (LEAST(e.real_date_end_enrollment, '2021-12-31'::timestamp) - GREATEST(e.real_date_start_enrollment, '2021-01-01'::timestamp))) / 86400 + 1)
        * (COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) / 100.0) AS adjusted_days
    FROM mcvl.enrollment e
    INNER JOIN sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2021
      AND e.real_date_start_enrollment <= '2021-12-31'::timestamp
      AND e.real_date_end_enrollment >= '2021-01-01'::timestamp
      AND e.cc_relationship_type = '000'
),
grouped21 AS (
    SELECT
        d.ipf,
        SUM(CASE WHEN d.cc_address = '08019' THEN d.adjusted_days ELSE 0 END)::int AS bcnc21,
        SUM(CASE WHEN d.cc_address = ANY(a.codes) AND d.cc_address <> '08019' THEN d.adjusted_days ELSE 0 END)::int AS bmac21,
        SUM(CASE WHEN LEFT(d.cc_address, 2) = '08' AND d.cc_address <> ALL(a.codes || ARRAY['08019']) THEN d.adjusted_days ELSE 0 END)::int AS provc21,
        SUM(CASE WHEN LEFT(d.cc_address, 2) IN ('17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS catc21,
        SUM(CASE WHEN LEFT(d.cc_address, 2) NOT IN ('08','17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS espc21
    FROM delimited21 d
    CROSS JOIN amb_codes a
    GROUP BY d.ipf
),
delimited19 AS (
    SELECT
        e.ipf,
        e.cc_address,
        (EXTRACT(EPOCH FROM (LEAST(e.real_date_end_enrollment, '2019-12-31'::timestamp) - GREATEST(e.real_date_start_enrollment, '2019-01-01'::timestamp))) / 86400 + 1)
        * (COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) / 100.0) AS adjusted_days
    FROM mcvl.enrollment e
    INNER JOIN sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2019
      AND e.real_date_start_enrollment <= '2019-12-31'::timestamp
      AND e.real_date_end_enrollment >= '2019-01-01'::timestamp
      AND e.cc_relationship_type = '000'
),
grouped19 AS (
    SELECT
        d.ipf,
        SUM(CASE WHEN d.cc_address = '08019' THEN d.adjusted_days ELSE 0 END)::int AS bcnc19,
        SUM(CASE WHEN d.cc_address = ANY(a.codes) AND d.cc_address <> '08019' THEN d.adjusted_days ELSE 0 END)::int AS bmac19,
        SUM(CASE WHEN LEFT(d.cc_address, 2) = '08' AND d.cc_address <> ALL(a.codes || ARRAY['08019']) THEN d.adjusted_days ELSE 0 END)::int AS provc19,
        SUM(CASE WHEN LEFT(d.cc_address, 2) IN ('17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS catc19,
        SUM(CASE WHEN LEFT(d.cc_address, 2) NOT IN ('08','17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS espc19
    FROM delimited19 d
    CROSS JOIN amb_codes a
    GROUP BY d.ipf
),
delimited13 AS (
    SELECT
        e.ipf,
        e.cc_address,
        (EXTRACT(EPOCH FROM (LEAST(e.real_date_end_enrollment, '2013-12-31'::timestamp) - GREATEST(e.real_date_start_enrollment, '2013-01-01'::timestamp))) / 86400 + 1)
        * (COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) / 100.0) AS adjusted_days
    FROM mcvl.enrollment e
    INNER JOIN sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2013
      AND e.real_date_start_enrollment <= '2013-12-31'::timestamp
      AND e.real_date_end_enrollment >= '2013-01-01'::timestamp
      AND e.cc_relationship_type = '000'
),
grouped13 AS (
    SELECT
        d.ipf,
        SUM(CASE WHEN d.cc_address = '08019' THEN d.adjusted_days ELSE 0 END)::int AS bcnc13,
        SUM(CASE WHEN d.cc_address = ANY(a.codes) AND d.cc_address <> '08019' THEN d.adjusted_days ELSE 0 END)::int AS bmac13,
        SUM(CASE WHEN LEFT(d.cc_address, 2) = '08' AND d.cc_address <> ALL(a.codes || ARRAY['08019']) THEN d.adjusted_days ELSE 0 END)::int AS provc13,
        SUM(CASE WHEN LEFT(d.cc_address, 2) IN ('17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS catc13,
        SUM(CASE WHEN LEFT(d.cc_address, 2) NOT IN ('08','17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS espc13
    FROM delimited13 d
    CROSS JOIN amb_codes a
    GROUP BY d.ipf
),
delimited08 AS (
    SELECT
        e.ipf,
        e.cc_address,
        (EXTRACT(EPOCH FROM (LEAST(e.real_date_end_enrollment, '2008-12-31'::timestamp) - GREATEST(e.real_date_start_enrollment, '2008-01-01'::timestamp))) / 86400 + 1)
        * (COALESCE(NULLIF(ROUND(CAST(e.part_time_coefficient AS NUMERIC) / 10, 2), 0), 100) / 100.0) AS adjusted_days
    FROM mcvl.enrollment e
    INNER JOIN sample_persons sp ON e.ipf = sp.ipf
    WHERE e.dataset = 2008
      AND e.real_date_start_enrollment <= '2008-12-31'::timestamp
      AND e.real_date_end_enrollment >= '2008-01-01'::timestamp
      AND e.cc_relationship_type = '000'
),
grouped08 AS (
    SELECT
        d.ipf,
        SUM(CASE WHEN d.cc_address = '08019' THEN d.adjusted_days ELSE 0 END)::int AS bcnc08,
        SUM(CASE WHEN d.cc_address = ANY(a.codes) AND d.cc_address <> '08019' THEN d.adjusted_days ELSE 0 END)::int AS bmac08,
        SUM(CASE WHEN LEFT(d.cc_address, 2) = '08' AND d.cc_address <> ALL(a.codes || ARRAY['08019']) THEN d.adjusted_days ELSE 0 END)::int AS provc08,
        SUM(CASE WHEN LEFT(d.cc_address, 2) IN ('17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS catc08,
        SUM(CASE WHEN LEFT(d.cc_address, 2) NOT IN ('08','17','25','43') THEN d.adjusted_days ELSE 0 END)::int AS espc08
    FROM delimited08 d
    CROSS JOIN amb_codes a
    GROUP BY d.ipf
),
final_aggregate AS (
    SELECT
        p.ipf,
        g21.bcnc21, g21.bmac21, g21.provc21, g21.catc21, g21.espc21,
        g19.bcnc19, g19.bmac19, g19.provc19, g19.catc19, g19.espc19,
        g13.bcnc13, g13.bmac13, g13.provc13, g13.catc13, g13.espc13,
        g08.bcnc08, g08.bmac08, g08.provc08, g08.catc08, g08.espc08
    FROM sample_persons p
    LEFT JOIN grouped21 g21 ON p.ipf = g21.ipf
    LEFT JOIN grouped19 g19 ON p.ipf = g19.ipf
    LEFT JOIN grouped13 g13 ON p.ipf = g13.ipf
    LEFT JOIN grouped08 g08 ON p.ipf = g08.ipf
)
SELECT * FROM final_aggregate;

CREATE INDEX ON sample_areas (ipf);
