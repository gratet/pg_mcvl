DROP MATERIALIZED VIEW IF EXISTS seville_labour_profile_2021_diagnostics;
DROP MATERIALIZED VIEW IF EXISTS seville_labour_profile_2021;
DROP MATERIALIZED VIEW IF EXISTS seville_city_worker_cohort_2021;

CREATE MATERIALIZED VIEW seville_city_worker_cohort_2021 AS
WITH seville_spells AS (
    SELECT
        e.dataset,
        e.ipf,
        e.cc_activity_cnae2009,
        e.job_contract_type,
        p.education_level,
        p.birth_country,
        p.nationality,
        GREATEST(e.real_date_start_enrollment, DATE '2021-01-01') AS overlap_start,
        LEAST(e.real_date_end_enrollment, DATE '2021-12-31') AS overlap_end,
        CASE
            WHEN e.real_date_start_enrollment BETWEEN DATE '2021-01-01' AND DATE '2021-12-31' THEN 1
            ELSE 0
        END AS signups_in_year
    FROM mcvl.enrollment e
    JOIN mcvl.person p
        ON p.dataset = e.dataset
       AND p.ipf = e.ipf
    WHERE e.dataset = 2021
      AND e.cc_address = '41091'
      AND e.cc_relationship_type = '000'
      AND e.real_date_start_enrollment <= DATE '2021-12-31'
      AND e.real_date_end_enrollment >= DATE '2021-01-01'
),
spell_metrics AS (
    SELECT
        s.dataset,
        s.ipf,
        CASE
            WHEN s.education_level IN ('10', '11', '20', '21', '22', '30') THEN 'Primary or less'
            WHEN s.education_level IN ('31', '32', '40', '41', '42', '43') THEN 'Secondary'
            WHEN s.education_level IN ('44', '45', '46', '47', '48') THEN 'Tertiary'
            ELSE 'Unknown or missing'
        END AS education_group,
        CASE
            WHEN COALESCE(NULLIF(s.birth_country, ''), 'N00') <> 'N00' THEN TRUE
            WHEN COALESCE(NULLIF(s.nationality, ''), 'N00') <> 'N00' THEN TRUE
            ELSE FALSE
        END AS immigrant_background,
        CASE
            WHEN s.cc_activity_cnae2009 IS NULL OR s.cc_activity_cnae2009 IN ('', '00') THEN 'Unknown or missing'
            WHEN SUBSTRING(s.cc_activity_cnae2009 FROM 1 FOR 2)::INT BETWEEN 1 AND 3 THEN 'Primary activities'
            WHEN SUBSTRING(s.cc_activity_cnae2009 FROM 1 FOR 2)::INT BETWEEN 5 AND 43 THEN 'Industry and construction'
            WHEN SUBSTRING(s.cc_activity_cnae2009 FROM 1 FOR 2)::INT BETWEEN 55 AND 56 THEN 'Hospitality and food services'
            WHEN SUBSTRING(s.cc_activity_cnae2009 FROM 1 FOR 2)::INT BETWEEN 84 AND 88 THEN 'Public and welfare services'
            WHEN SUBSTRING(s.cc_activity_cnae2009 FROM 1 FOR 2)::INT BETWEEN 45 AND 53 THEN 'Market services'
            WHEN SUBSTRING(s.cc_activity_cnae2009 FROM 1 FOR 2)::INT BETWEEN 58 AND 82 THEN 'Market services'
            ELSE 'Other services'
        END AS sector_group,
        (s.overlap_end - s.overlap_start + 1) AS days_worked,
        CASE
            WHEN UPPER(COALESCE(ct.label, '')) LIKE '%TEMPORAL%'
              OR UPPER(COALESCE(ct.label, '')) LIKE '%DURACION DETER%'
              OR UPPER(COALESCE(ct.label, '')) LIKE '%INTERINIDAD%'
              OR UPPER(COALESCE(ct.label, '')) LIKE '%PRACTICAS%'
              OR UPPER(COALESCE(ct.label, '')) LIKE '%FORMACION%'
            THEN (s.overlap_end - s.overlap_start + 1)
            ELSE 0
        END AS temporary_days,
        s.signups_in_year
    FROM seville_spells s
    LEFT JOIN lookup.contract_type ct
        ON ct.key = s.job_contract_type
),
dominant_sector AS (
    SELECT
        ipf,
        sector_group,
        ROW_NUMBER() OVER (
            PARTITION BY ipf
            ORDER BY SUM(days_worked) DESC, sector_group
        ) AS sector_rank
    FROM spell_metrics
    GROUP BY ipf, sector_group
),
earnings_proxy AS (
    SELECT
        dataset,
        ipf,
        SUM(
            COALESCE(monetary_retribution_noil, monetary_retribution, 0) +
            COALESCE(monetary_retribution_il, 0) +
            COALESCE(species_retribution_noil, species_retribution, 0) +
            COALESCE(species_retribution_il, 0)
        ) AS annual_earnings_proxy
    FROM mcvl.tax_data
    WHERE dataset = 2021
    GROUP BY dataset, ipf
)
SELECT
    sm.dataset,
    sm.ipf,
    COALESCE(ds.sector_group, 'Unknown or missing') AS sector_group,
    MAX(sm.education_group) AS education_group,
    BOOL_OR(sm.immigrant_background) AS immigrant_background,
    SUM(sm.days_worked)::INT AS total_days_worked,
    SUM(sm.temporary_days)::INT AS temporary_days,
    ROUND(SUM(sm.temporary_days)::NUMERIC / NULLIF(SUM(sm.days_worked), 0), 4) AS temporary_days_share,
    SUM(sm.signups_in_year)::INT AS signups_in_year,
    ep.annual_earnings_proxy,
    (MAX(sm.education_group) = 'Unknown or missing') AS missing_education,
    (COALESCE(ds.sector_group, 'Unknown or missing') = 'Unknown or missing') AS missing_sector,
    (ep.annual_earnings_proxy IS NULL) AS missing_earnings_proxy
FROM spell_metrics sm
LEFT JOIN dominant_sector ds
    ON ds.ipf = sm.ipf
   AND ds.sector_rank = 1
LEFT JOIN earnings_proxy ep
    ON ep.dataset = sm.dataset
   AND ep.ipf = sm.ipf
GROUP BY sm.dataset, sm.ipf, ds.sector_group, ep.annual_earnings_proxy;

CREATE UNIQUE INDEX seville_city_worker_cohort_2021_ipf_idx
    ON seville_city_worker_cohort_2021 (ipf);


CREATE MATERIALIZED VIEW seville_labour_profile_2021 AS
SELECT
    dataset,
    sector_group,
    education_group,
    COUNT(*) AS workforce_count,
    ROUND(AVG(temporary_days_share), 4) AS mean_temporary_days_share,
    ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_days_worked))::NUMERIC, 1) AS median_days_worked,
    ROUND(AVG(signups_in_year), 2) AS mean_signups_in_year,
    ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY annual_earnings_proxy) FILTER (WHERE annual_earnings_proxy IS NOT NULL))::NUMERIC, 2) AS median_earnings_proxy,
    ROUND(AVG(CASE WHEN immigrant_background THEN 1.0 ELSE 0.0 END), 4) AS immigrant_background_share,
    COUNT(*) FILTER (WHERE NOT missing_earnings_proxy) AS workers_with_earnings_proxy,
    COUNT(*) FILTER (WHERE missing_education) AS missing_education_workers,
    COUNT(*) FILTER (WHERE missing_sector) AS missing_sector_workers,
    COUNT(*) FILTER (WHERE missing_earnings_proxy) AS missing_earnings_proxy_workers
FROM seville_city_worker_cohort_2021
GROUP BY dataset, sector_group, education_group
ORDER BY workforce_count DESC, sector_group, education_group;
