CREATE MATERIALIZED VIEW barcelona_workers_2008_2021 AS
SELECT DISTINCT p.ipf
FROM mcvl.person p
JOIN mcvl.enrollment e ON p.ipf = e.ipf
WHERE e.real_date_end_enrollment BETWEEN '2008-01-01' AND '2021-12-31'
AND e.cc_address = '08019'
AND e.cc_relationship_type = '000'
AND p.dataset = '2021';

CREATE INDEX idx_barcelona_workers_2008_2021_ipf ON barcelona_workers_2008_2021(ipf);﻿
