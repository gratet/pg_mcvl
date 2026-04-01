BEGIN;
DROP MATERIALIZED VIEW IF EXISTS barcelona_workers_2008_2021 CASCADE;

CREATE MATERIALIZED VIEW barcelona_workers_2008_2021 AS
SELECT DISTINCT p.ipf
FROM mcvl.person p
JOIN mcvl.enrollment e ON p.ipf = e.ipf
WHERE p.dataset = 2019
AND e.cc_address = '08019'
AND e.real_date_end_enrollment >= '2008-01-01'::timestamp
AND e.cc_relationship_type IN ('000');
--AND e.cc_relationship_type IN ('000', '100', '109', '130', '139', '150', '189', 
--'200', '209', '230', '239', '250', '289', 
--'300', '309', '330', '339', '350', '389',
--'401','402','403','404','408','410','418','420','421','430','441','450',
--'501','502','503','508','510','518','520','530','540','541','550','552','990');


CREATE INDEX idx_barcelona_workers_2008_2021_ipf ON barcelona_workers_2008_2021(ipf);
COMMIT;

-- NOW, GO AND RECREATE THE OTHER MATERIALIZED VIEWS USING V3 QUERIES
