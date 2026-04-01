-- Template: city-specific workplace cohort
-- Replace placeholders before execution.

WITH city_spells AS (
    SELECT
        e.dataset,
        e.ipf,
        GREATEST(e.real_date_start_enrollment, DATE '{{START_DATE}}') AS overlap_start,
        LEAST(e.real_date_end_enrollment, DATE '{{END_DATE}}') AS overlap_end
    FROM mcvl.enrollment e
    WHERE e.dataset = {{DATASET_YEAR}}
      AND e.cc_address = '{{CITY_CODE}}'
      AND e.cc_relationship_type = '000'
      AND e.real_date_start_enrollment <= DATE '{{END_DATE}}'
      AND e.real_date_end_enrollment >= DATE '{{START_DATE}}'
)
SELECT
    dataset,
    ipf,
    SUM(overlap_end - overlap_start + 1)::INT AS days_with_contract_in_city
FROM city_spells
GROUP BY dataset, ipf;
