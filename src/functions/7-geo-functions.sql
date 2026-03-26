CREATE OR REPLACE VIEW geo.admin_unit_latest AS
SELECT DISTINCT ON (unit_level, ine_code)
    admin_unit_version_id,
    source_name,
    source_identifier,
    source_snapshot_date,
    unit_level,
    ine_code,
    province_code,
    municipality_code,
    name,
    valid_from,
    valid_to,
    is_current,
    geom
FROM geo.admin_unit_version
ORDER BY
    unit_level,
    ine_code,
    is_current DESC,
    COALESCE(valid_to, DATE '9999-12-31') DESC,
    COALESCE(source_snapshot_date, DATE '9999-12-31') DESC,
    admin_unit_version_id DESC;


CREATE OR REPLACE VIEW geo.mcvl_observed_location_codes AS
SELECT DISTINCT
    'person.habitual_residence'::TEXT AS code_source,
    dataset,
    habitual_residence AS mcvl_code
FROM mcvl.person
WHERE habitual_residence IS NOT NULL

UNION

SELECT DISTINCT
    'enrollment.cc_address'::TEXT AS code_source,
    dataset,
    cc_address AS mcvl_code
FROM mcvl.enrollment
WHERE cc_address IS NOT NULL;


CREATE OR REPLACE VIEW geo.mcvl_observed_location_code_coverage AS
SELECT
    o.code_source,
    o.dataset,
    o.mcvl_code,
    u.population_year,
    u.population_year_offset,
    u.area_kind,
    u.label,
    u.province_code,
    (u.mcvl_code IS NOT NULL) AS has_spatial_unit,
    (u.geom IS NOT NULL) AS has_geometry
FROM geo.mcvl_observed_location_codes o
LEFT JOIN geo.mcvl_spatial_unit_year u
    ON u.dataset = o.dataset
   AND u.mcvl_code = o.mcvl_code;


CREATE OR REPLACE FUNCTION geo.validate_dataset_mcvl_codes(
    p_dataset SMALLINT,
    p_code_source TEXT DEFAULT 'all'
)
RETURNS TABLE (
    code_source TEXT,
    dataset SMALLINT,
    mcvl_code TEXT,
    observed_rows BIGINT,
    expected_unit BOOLEAN,
    observed_code BOOLEAN,
    comparison_status TEXT,
    area_kind TEXT,
    label TEXT,
    province_code TEXT,
    has_geometry BOOLEAN
)
LANGUAGE SQL
STABLE
AS $$
WITH requested_sources AS (
    SELECT
        UNNEST(
            CASE
                WHEN p_code_source = 'all' THEN ARRAY['person.habitual_residence', 'enrollment.cc_address']::TEXT[]
                ELSE ARRAY[p_code_source]::TEXT[]
            END
        ) AS code_source
),
observed AS (
    SELECT
        'person.habitual_residence'::TEXT AS code_source,
        p_dataset AS dataset,
        habitual_residence AS mcvl_code,
        COUNT(*)::BIGINT AS observed_rows
    FROM mcvl.person
    WHERE dataset = p_dataset
      AND habitual_residence IS NOT NULL
      AND p_code_source IN ('all', 'person.habitual_residence')
    GROUP BY habitual_residence

    UNION ALL

    SELECT
        'enrollment.cc_address'::TEXT AS code_source,
        p_dataset AS dataset,
        cc_address AS mcvl_code,
        COUNT(*)::BIGINT AS observed_rows
    FROM mcvl.enrollment
    WHERE dataset = p_dataset
      AND cc_address IS NOT NULL
      AND p_code_source IN ('all', 'enrollment.cc_address')
    GROUP BY cc_address
),
expected AS (
    SELECT
        rs.code_source,
        u.dataset,
        u.mcvl_code,
        u.area_kind,
        u.label,
        u.province_code,
        (u.geom IS NOT NULL) AS has_geometry
    FROM requested_sources rs
    CROSS JOIN geo.mcvl_spatial_unit_year u
    WHERE u.dataset = p_dataset
)
SELECT
    COALESCE(e.code_source, o.code_source) AS code_source,
    COALESCE(e.dataset, o.dataset) AS dataset,
    COALESCE(e.mcvl_code, o.mcvl_code) AS mcvl_code,
    COALESCE(o.observed_rows, 0) AS observed_rows,
    (e.mcvl_code IS NOT NULL) AS expected_unit,
    (o.mcvl_code IS NOT NULL) AS observed_code,
    CASE
        WHEN e.mcvl_code IS NOT NULL AND o.mcvl_code IS NOT NULL THEN 'expected_and_observed'
        WHEN e.mcvl_code IS NOT NULL AND o.mcvl_code IS NULL THEN 'expected_but_not_observed'
        ELSE 'observed_but_not_expected'
    END AS comparison_status,
    e.area_kind,
    e.label,
    e.province_code,
    COALESCE(e.has_geometry, FALSE) AS has_geometry
FROM expected e
FULL OUTER JOIN observed o
    ON o.code_source = e.code_source
   AND o.dataset = e.dataset
   AND o.mcvl_code = e.mcvl_code
ORDER BY code_source, mcvl_code;
$$;


CREATE OR REPLACE FUNCTION geo.ingest_admin_unit_source_import(
    p_boundary_source TEXT DEFAULT 'IGN/CNIG AdministrativeUnit current snapshot'
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_snapshot_date DATE;
BEGIN
    SELECT MAX(source_snapshot_date)
    INTO v_snapshot_date
    FROM geo.admin_unit_source_import;

    IF v_snapshot_date IS NULL THEN
        RAISE EXCEPTION 'geo.admin_unit_source_import is empty or missing source_snapshot_date values';
    END IF;

    DELETE FROM geo.admin_unit_version
    WHERE source_snapshot_date = v_snapshot_date
      AND source_name IN (p_boundary_source, 'Derived province dissolve from municipalities');

    INSERT INTO geo.admin_unit_version (
        source_name,
        source_identifier,
        source_snapshot_date,
        unit_level,
        ine_code,
        province_code,
        municipality_code,
        name,
        valid_from,
        valid_to,
        is_current,
        geom
    )
    SELECT
        p_boundary_source,
        source_gml_id,
        source_snapshot_date,
        'municipality',
        RIGHT(LPAD(source_national_code, 11, '0'), 5),
        LEFT(RIGHT(LPAD(source_national_code, 11, '0'), 5), 2),
        RIGHT(LPAD(source_national_code, 11, '0'), 5),
        COALESCE(NULLIF(source_name, ''), RIGHT(LPAD(source_national_code, 11, '0'), 5)),
        NULL,
        NULL,
        TRUE,
        ST_Multi(ST_Force2D(geom))
    FROM geo.admin_unit_source_import
    WHERE RIGHT(LPAD(source_national_code, 11, '0'), 5) <> '00000'
    ON CONFLICT (unit_level, ine_code, source_identifier) DO UPDATE
    SET
        source_name = EXCLUDED.source_name,
        source_snapshot_date = EXCLUDED.source_snapshot_date,
        province_code = EXCLUDED.province_code,
        municipality_code = EXCLUDED.municipality_code,
        name = EXCLUDED.name,
        valid_from = EXCLUDED.valid_from,
        valid_to = EXCLUDED.valid_to,
        is_current = EXCLUDED.is_current,
        geom = EXCLUDED.geom;

    INSERT INTO geo.admin_unit_version (
        source_name,
        source_identifier,
        source_snapshot_date,
        unit_level,
        ine_code,
        province_code,
        municipality_code,
        name,
        valid_from,
        valid_to,
        is_current,
        geom
    )
    SELECT
        'Derived province dissolve from municipalities',
        'province-' || v_snapshot_date::TEXT || '-' || province_code,
        v_snapshot_date,
        'province',
        province_code,
        province_code,
        NULL,
        COALESCE(lp.label, province_code),
        NULL,
        NULL,
        TRUE,
        ST_Multi(ST_CollectionExtract(ST_UnaryUnion(ST_Collect(geom)), 3))
    FROM geo.admin_unit_version m
    LEFT JOIN lookup.province lp
        ON lp.key = m.province_code
    WHERE m.source_name = p_boundary_source
      AND m.source_snapshot_date = v_snapshot_date
      AND m.unit_level = 'municipality'
    GROUP BY province_code, lp.label
    ON CONFLICT (unit_level, ine_code, source_identifier) DO UPDATE
    SET
        source_name = EXCLUDED.source_name,
        source_snapshot_date = EXCLUDED.source_snapshot_date,
        province_code = EXCLUDED.province_code,
        municipality_code = EXCLUDED.municipality_code,
        name = EXCLUDED.name,
        valid_from = EXCLUDED.valid_from,
        valid_to = EXCLUDED.valid_to,
        is_current = EXCLUDED.is_current,
        geom = EXCLUDED.geom;
END;
$$;


CREATE OR REPLACE FUNCTION geo.refresh_mcvl_spatial_units(
    p_population_threshold INTEGER DEFAULT 40000,
    p_population_year_offset INTEGER DEFAULT 1
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_population_threshold < 0 THEN
        RAISE EXCEPTION 'Population threshold must be non-negative';
    END IF;

    TRUNCATE TABLE geo.mcvl_spatial_unit_year;
    TRUNCATE TABLE geo.mcvl_municipality_resolution_year;

    WITH dataset_years AS (
        SELECT DISTINCT
            SUBSTRING(n.nspname FROM 5)::SMALLINT AS dataset
        FROM pg_inherits i
        JOIN pg_class c
            ON c.oid = i.inhrelid
        JOIN pg_namespace n
            ON n.oid = c.relnamespace
        WHERE c.relname IN ('person', 'enrollment')
          AND n.nspname ~ '^mcvl[0-9]{4}$'
    ),
    municipality_geometries AS (
        SELECT
            municipality_code,
            province_code,
            name,
            geom
        FROM geo.admin_unit_latest
        WHERE unit_level = 'municipality'
    )
    INSERT INTO geo.mcvl_municipality_resolution_year (
        dataset,
        population_year,
        population_year_offset,
        municipality_code,
        province_code,
        municipality_name,
        population,
        population_threshold,
        is_disclosed,
        has_geometry,
        mcvl_code
    )
    SELECT
        d.dataset,
        d.dataset + p_population_year_offset,
        p_population_year_offset,
        p.municipality_code,
        p.province_code,
        p.municipality_name,
        p.population,
        p_population_threshold,
        (p.population > p_population_threshold) AS is_disclosed,
        (mg.municipality_code IS NOT NULL) AS has_geometry,
        CASE
            WHEN p.population > p_population_threshold THEN p.municipality_code
            ELSE p.province_code || '000'
        END AS mcvl_code
    FROM dataset_years d
    JOIN geo.population_year p
        ON p.year = d.dataset + p_population_year_offset
    LEFT JOIN municipality_geometries mg
        ON mg.municipality_code = p.municipality_code;

    INSERT INTO geo.mcvl_spatial_unit_year (
        dataset,
        population_year,
        population_year_offset,
        mcvl_code,
        area_kind,
        province_code,
        municipality_code,
        label,
        population_threshold,
        source_boundary_mode,
        member_municipality_count,
        geom
    )
    SELECT
        r.dataset,
        r.population_year,
        r.population_year_offset,
        r.municipality_code,
        'municipality',
        r.province_code,
        r.municipality_code,
        mg.name,
        r.population_threshold,
        'current_geometry_snapshot',
        1,
        mg.geom
    FROM geo.mcvl_municipality_resolution_year r
    JOIN geo.admin_unit_latest mg
        ON mg.unit_level = 'municipality'
       AND mg.municipality_code = r.municipality_code
    WHERE r.is_disclosed
    ON CONFLICT (dataset, mcvl_code) DO UPDATE
    SET
        population_year = EXCLUDED.population_year,
        population_year_offset = EXCLUDED.population_year_offset,
        area_kind = EXCLUDED.area_kind,
        province_code = EXCLUDED.province_code,
        municipality_code = EXCLUDED.municipality_code,
        label = EXCLUDED.label,
        population_threshold = EXCLUDED.population_threshold,
        source_boundary_mode = EXCLUDED.source_boundary_mode,
        member_municipality_count = EXCLUDED.member_municipality_count,
        geom = EXCLUDED.geom;

    INSERT INTO geo.mcvl_spatial_unit_year (
        dataset,
        population_year,
        population_year_offset,
        mcvl_code,
        area_kind,
        province_code,
        municipality_code,
        label,
        population_threshold,
        source_boundary_mode,
        member_municipality_count,
        geom
    )
    SELECT
        r.dataset,
        r.population_year,
        r.population_year_offset,
        r.province_code || '000',
        'province_rest',
        r.province_code,
        NULL,
        COALESCE('Resto de ' || lp.label, 'Resto de provincia ' || r.province_code),
        r.population_threshold,
        'dissolved_current_municipalities',
        COUNT(*)::INTEGER,
        ST_Multi(ST_CollectionExtract(ST_UnaryUnion(ST_Collect(mg.geom)), 3))
    FROM geo.mcvl_municipality_resolution_year r
    JOIN geo.admin_unit_latest mg
        ON mg.unit_level = 'municipality'
       AND mg.municipality_code = r.municipality_code
    LEFT JOIN lookup.province lp
        ON lp.key = r.province_code
    WHERE NOT r.is_disclosed
    GROUP BY r.dataset, r.population_year, r.population_year_offset, r.province_code, r.population_threshold, lp.label
    ON CONFLICT (dataset, mcvl_code) DO UPDATE
    SET
        population_year = EXCLUDED.population_year,
        population_year_offset = EXCLUDED.population_year_offset,
        area_kind = EXCLUDED.area_kind,
        province_code = EXCLUDED.province_code,
        municipality_code = EXCLUDED.municipality_code,
        label = EXCLUDED.label,
        population_threshold = EXCLUDED.population_threshold,
        source_boundary_mode = EXCLUDED.source_boundary_mode,
        member_municipality_count = EXCLUDED.member_municipality_count,
        geom = EXCLUDED.geom;

    INSERT INTO geo.mcvl_spatial_unit_year (
        dataset,
        population_year,
        population_year_offset,
        mcvl_code,
        area_kind,
        province_code,
        municipality_code,
        label,
        population_threshold,
        source_boundary_mode,
        member_municipality_count,
        geom
    )
    SELECT DISTINCT
        dataset,
        population_year,
        population_year_offset,
        '00000',
        'unknown_or_nonresident',
        NULL,
        NULL,
        'No consta o fuera de Espana',
        p_population_threshold,
        'not_mappable',
        0,
        NULL
    FROM geo.mcvl_municipality_resolution_year
    ON CONFLICT (dataset, mcvl_code) DO UPDATE
    SET
        population_year = EXCLUDED.population_year,
        population_year_offset = EXCLUDED.population_year_offset,
        area_kind = EXCLUDED.area_kind,
        province_code = EXCLUDED.province_code,
        municipality_code = EXCLUDED.municipality_code,
        label = EXCLUDED.label,
        population_threshold = EXCLUDED.population_threshold,
        source_boundary_mode = EXCLUDED.source_boundary_mode,
        member_municipality_count = EXCLUDED.member_municipality_count,
        geom = EXCLUDED.geom;
END;
$$;
