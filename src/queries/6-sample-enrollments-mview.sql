CREATE MATERIALIZED VIEW sample_enrollments AS
WITH enrollments21 AS (
    SELECT s.ipf, COUNT(real_date_end_enrollment) AS enrollments21
    FROM mcvl.enrollment e
	INNER JOIN sample_persons s ON s.ipf=e.ipf 
    WHERE dataset=2021
	AND real_date_end_enrollment >= '2021-01-01'::timestamp
    AND cc_relationship_type = '000'
    GROUP BY s.ipf
),
enrollments19 AS (
    SELECT ipf, COUNT(real_date_end_enrollment) AS enrollments19
    FROM mcvl.enrollment
	INNER JOIN sample_persons s ON s.ipf=e.ipf 
    WHERE dataset=2021
	AND real_date_start_enrollment >= '2019-01-01'::timestamp
    AND real_date_end_enrollment <= '2019-12-31'::timestamp
    AND cc_relationship_type = '000'
    GROUP BY ipf
),
enrollments13 AS (
    SELECT ipf, COUNT(real_date_end_enrollment) AS enrollments13
    FROM mcvl.enrollment
	INNER JOIN sample_persons s ON s.ipf=e.ipf 
    WHERE dataset=2021
    AND real_date_start_enrollment >= '2013-01-01'::timestamp
    AND real_date_end_enrollment <= '2013-12-31'::timestamp
    AND cc_relationship_type = '000'
    GROUP BY ipf
),
enrollments08 AS (
    SELECT ipf, COUNT(real_date_end_enrollment) AS enrollments08
    FROM mcvl.enrollment
    WHERE real_date_start_enrollment >= '2008-01-01'::timestamp
    AND real_date_end_enrollment <= '2008-12-31'::timestamp
    AND cc_relationship_type = '000'
    GROUP BY ipf
),
final_aggregate AS (
    -- final_aggregate definition using JOINs on sample_persons and tax CTEs
    SELECT 
        p.ipf,
        enrollments21,enrollments19,enrollments13,enrollments08
    FROM 
        sample_persons p
	
	LEFT JOIN enrollments21 en21 ON p.ipf=en21.ipf
	LEFT JOIN enrollments19 en19 ON p.ipf=en19.ipf
	LEFT JOIN enrollments13 en13 ON p.ipf=en13.ipf
	LEFT JOIN enrollments08 en08 ON p.ipf=en08.ipf
)
SELECT * FROM final_aggregate;


-- After creating the materialized view, create an index on the ipf column
CREATE INDEX ON sample_enrollments (ipf);
