DROP MATERIALIZED VIEW IF EXISTS madrid_population_reference_2022;

CREATE MATERIALIZED VIEW madrid_population_reference_2022 AS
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
    SUM(r.population) AS reference_population,
    ST_Transform(g.geom, 4326)::geometry(MultiPolygon, 4326) AS geom
FROM geo.mcvl_spatial_unit_year g
LEFT JOIN geo.mcvl_municipality_resolution_year r
    ON r.dataset = g.dataset
   AND r.mcvl_code = g.mcvl_code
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

CREATE UNIQUE INDEX madrid_population_reference_2022_mcvl_code_idx
    ON madrid_population_reference_2022 (mcvl_code);

CREATE INDEX madrid_population_reference_2022_geom_idx
    ON madrid_population_reference_2022 USING GIST (geom);
