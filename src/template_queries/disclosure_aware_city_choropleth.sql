-- Template: disclosure-aware choropleth for dependence on city employment
-- Replace placeholders before execution.

WITH residence_year AS (
    SELECT
        p.ipf,
        p.habitual_residence AS residence_code
    FROM mcvl.person p
    WHERE p.dataset = {{DATASET_YEAR}}
      AND p.habitual_residence IS NOT NULL
),
city_workers AS (
    SELECT DISTINCT
        e.ipf
    FROM mcvl.enrollment e
    WHERE e.dataset = {{DATASET_YEAR}}
      AND e.cc_address = '{{CITY_CODE}}'
      AND e.cc_relationship_type = '000'
      AND e.real_date_start_enrollment <= DATE '{{END_DATE}}'
      AND e.real_date_end_enrollment >= DATE '{{START_DATE}}'
)
SELECT
    g.dataset,
    g.mcvl_code,
    g.label,
    g.area_kind,
    COUNT(r.ipf) AS residents_total,
    COUNT(cw.ipf) AS residents_with_city_spell,
    ROUND(COUNT(cw.ipf)::NUMERIC / NULLIF(COUNT(r.ipf), 0), 4) AS city_dependence_share,
    g.geom
FROM geo.mcvl_spatial_unit_year g
LEFT JOIN residence_year r
    ON r.residence_code = g.mcvl_code
LEFT JOIN city_workers cw
    ON cw.ipf = r.ipf
WHERE g.dataset = {{DATASET_YEAR}}
  AND g.province_code = '{{PROVINCE_CODE}}'
GROUP BY g.dataset, g.mcvl_code, g.label, g.area_kind, g.geom;
