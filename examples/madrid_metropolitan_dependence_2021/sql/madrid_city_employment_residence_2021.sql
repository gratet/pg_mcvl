DROP MATERIALIZED VIEW IF EXISTS madrid_city_employment_residence_2021;

CREATE MATERIALIZED VIEW madrid_city_employment_residence_2021 AS
WITH residence_2021 AS (
    SELECT
        p.ipf,
        p.habitual_residence AS residence_code
    FROM mcvl.person p
    WHERE p.dataset = 2021
      AND p.habitual_residence IS NOT NULL
),
employed_anywhere_2021 AS (
    SELECT DISTINCT
        e.ipf
    FROM mcvl.enrollment e
    WHERE e.dataset = 2021
      AND e.cc_relationship_type = '000'
      AND e.real_date_start_enrollment <= DATE '2021-12-31'
      AND e.real_date_end_enrollment >= DATE '2021-01-01'
),
madrid_city_workers_2021 AS (
    SELECT DISTINCT
        e.ipf
    FROM mcvl.enrollment e
    WHERE e.dataset = 2021
      AND e.cc_address = '28079'
      AND e.cc_relationship_type = '000'
      AND e.real_date_start_enrollment <= DATE '2021-12-31'
      AND e.real_date_end_enrollment >= DATE '2021-01-01'
)
SELECT
    g.dataset,
    g.population_year,
    g.population_year_offset,
    g.population_threshold,
    g.mcvl_code,
    g.area_kind,
    g.province_code,
    g.label,
    g.member_municipality_count,
    COUNT(r.ipf) AS sample_residents_total,
    COUNT(ea.ipf) AS sample_employed_residents,
    COUNT(mw.ipf) AS sample_workers_in_madrid_city,
    ROUND(COUNT(mw.ipf)::NUMERIC / NULLIF(COUNT(ea.ipf), 0), 6) AS share_workers_in_madrid_city_among_employed,
    ROUND(COUNT(mw.ipf)::NUMERIC / NULLIF(COUNT(r.ipf), 0), 6) AS share_workers_in_madrid_city_among_all_residents,
    ST_Transform(g.geom, 4326)::geometry(MultiPolygon, 4326) AS geom
FROM geo.mcvl_spatial_unit_year g
LEFT JOIN residence_2021 r
    ON r.residence_code = g.mcvl_code
LEFT JOIN employed_anywhere_2021 ea
    ON ea.ipf = r.ipf
LEFT JOIN madrid_city_workers_2021 mw
    ON mw.ipf = r.ipf
WHERE g.dataset = 2021
  AND g.province_code = '28'
  AND g.area_kind <> 'unknown_or_nonresident'
GROUP BY
    g.dataset,
    g.population_year,
    g.population_year_offset,
    g.population_threshold,
    g.mcvl_code,
    g.area_kind,
    g.province_code,
    g.label,
    g.member_municipality_count,
    g.geom;

CREATE UNIQUE INDEX madrid_city_employment_residence_2021_mcvl_code_idx
    ON madrid_city_employment_residence_2021 (mcvl_code);

CREATE INDEX madrid_city_employment_residence_2021_geom_idx
    ON madrid_city_employment_residence_2021 USING GIST (geom);
