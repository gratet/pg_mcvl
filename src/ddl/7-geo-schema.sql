CREATE EXTENSION IF NOT EXISTS postgis;

CREATE SCHEMA IF NOT EXISTS geo;

CREATE TABLE IF NOT EXISTS geo.admin_unit_source_import (
    source_gml_id TEXT PRIMARY KEY,
    source_national_code TEXT NOT NULL CHECK (source_national_code ~ '^[0-9]+$'),
    source_local_id TEXT,
    source_namespace TEXT,
    source_name TEXT,
    source_snapshot_date DATE,
    geom geometry(MultiPolygon, 4258) NOT NULL
);

CREATE TABLE IF NOT EXISTS geo.admin_unit_version (
    admin_unit_version_id BIGSERIAL PRIMARY KEY,
    source_name TEXT NOT NULL,
    source_identifier TEXT NOT NULL,
    source_snapshot_date DATE,
    unit_level TEXT NOT NULL CHECK (unit_level IN ('municipality', 'province')),
    ine_code TEXT NOT NULL CHECK (ine_code ~ '^[0-9]{2}([0-9]{3})?$'),
    province_code TEXT NOT NULL CHECK (province_code ~ '^[0-9]{2}$'),
    municipality_code TEXT CHECK (municipality_code IS NULL OR municipality_code ~ '^[0-9]{5}$'),
    name TEXT NOT NULL,
    valid_from DATE,
    valid_to DATE,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,
    geom geometry(MultiPolygon, 4258) NOT NULL,
    UNIQUE (unit_level, ine_code, source_identifier)
);

CREATE TABLE IF NOT EXISTS geo.population_year (
    year SMALLINT NOT NULL CHECK (year >= 1900 AND year <= 9999),
    municipality_code TEXT NOT NULL CHECK (municipality_code ~ '^[0-9]{5}$'),
    province_code TEXT NOT NULL CHECK (province_code ~ '^[0-9]{2}$'),
    municipality_name TEXT NOT NULL,
    population INTEGER NOT NULL CHECK (population >= 0),
    source_name TEXT NOT NULL DEFAULT 'INE DPOP',
    source_identifier TEXT,
    PRIMARY KEY (year, municipality_code)
);

CREATE TABLE IF NOT EXISTS geo.mcvl_municipality_resolution_year (
    dataset SMALLINT NOT NULL CHECK (dataset >= 1000 AND dataset <= 9999),
    population_year SMALLINT NOT NULL CHECK (population_year >= 1900 AND population_year <= 9999),
    population_year_offset SMALLINT NOT NULL,
    municipality_code TEXT NOT NULL CHECK (municipality_code ~ '^[0-9]{5}$'),
    province_code TEXT NOT NULL CHECK (province_code ~ '^[0-9]{2}$'),
    municipality_name TEXT NOT NULL,
    population INTEGER NOT NULL CHECK (population >= 0),
    population_threshold INTEGER NOT NULL CHECK (population_threshold >= 0),
    is_disclosed BOOLEAN NOT NULL,
    has_geometry BOOLEAN NOT NULL,
    mcvl_code TEXT NOT NULL CHECK (mcvl_code ~ '^[0-9]{5}$'),
    PRIMARY KEY (dataset, municipality_code)
);

CREATE TABLE IF NOT EXISTS geo.mcvl_spatial_unit_year (
    dataset SMALLINT NOT NULL CHECK (dataset >= 1000 AND dataset <= 9999),
    population_year SMALLINT NOT NULL CHECK (population_year >= 1900 AND population_year <= 9999),
    population_year_offset SMALLINT NOT NULL,
    mcvl_code TEXT NOT NULL CHECK (mcvl_code ~ '^[0-9]{5}$'),
    area_kind TEXT NOT NULL CHECK (area_kind IN ('municipality', 'province_rest', 'unknown_or_nonresident')),
    province_code TEXT CHECK (province_code IS NULL OR province_code ~ '^[0-9]{2}$'),
    municipality_code TEXT CHECK (municipality_code IS NULL OR municipality_code ~ '^[0-9]{5}$'),
    label TEXT NOT NULL,
    population_threshold INTEGER NOT NULL CHECK (population_threshold >= 0),
    source_boundary_mode TEXT NOT NULL,
    member_municipality_count INTEGER NOT NULL DEFAULT 0 CHECK (member_municipality_count >= 0),
    geom geometry(MultiPolygon, 4258),
    PRIMARY KEY (dataset, mcvl_code)
);

CREATE INDEX IF NOT EXISTS admin_unit_version_geom_idx
    ON geo.admin_unit_version USING GIST (geom);

CREATE INDEX IF NOT EXISTS admin_unit_version_lookup_idx
    ON geo.admin_unit_version (unit_level, ine_code, is_current, source_snapshot_date);

CREATE INDEX IF NOT EXISTS population_year_province_idx
    ON geo.population_year (year, province_code);

CREATE INDEX IF NOT EXISTS mcvl_municipality_resolution_year_code_idx
    ON geo.mcvl_municipality_resolution_year (dataset, mcvl_code, is_disclosed);

CREATE INDEX IF NOT EXISTS mcvl_spatial_unit_year_geom_idx
    ON geo.mcvl_spatial_unit_year USING GIST (geom);
