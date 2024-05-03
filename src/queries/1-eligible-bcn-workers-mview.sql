--DROP MATERIALIZED VIEW IF EXISTS barcelona_workers_2008_2021;

CREATE MATERIALIZED VIEW barcelona_workers_2008_2021 AS
SELECT DISTINCT p.ipf
FROM mcvl.person p
JOIN mcvl.enrollment e ON p.ipf = e.ipf
WHERE p.dataset = 2021
AND e.cc_address = '08019'
AND e.cc_relationship_type = '000'
AND e.real_date_end_enrollment >= '2008-01-01'::timestamp;

CREATE INDEX idx_barcelona_workers_2008_2021_ipf ON barcelona_workers_2008_2021(ipf);
