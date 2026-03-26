DROP MATERIALIZED VIEW IF EXISTS seville_labour_profile_2021_diagnostics;

CREATE MATERIALIZED VIEW seville_labour_profile_2021_diagnostics AS
SELECT
    dataset,
    COUNT(*) AS cohort_size,
    ROUND(AVG(temporary_days_share), 4) AS mean_temporary_days_share,
    ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_days_worked))::NUMERIC, 1) AS median_days_worked,
    ROUND(AVG(signups_in_year), 2) AS mean_signups_in_year,
    ROUND(AVG(CASE WHEN immigrant_background THEN 1.0 ELSE 0.0 END), 4) AS immigrant_background_share,
    ROUND(COUNT(*) FILTER (WHERE missing_education)::NUMERIC / NULLIF(COUNT(*), 0), 4) AS missing_education_share,
    ROUND(COUNT(*) FILTER (WHERE missing_sector)::NUMERIC / NULLIF(COUNT(*), 0), 4) AS missing_sector_share,
    ROUND(COUNT(*) FILTER (WHERE missing_earnings_proxy)::NUMERIC / NULLIF(COUNT(*), 0), 4) AS missing_earnings_proxy_share,
    COUNT(*) FILTER (WHERE sector_group = 'Unknown or missing') AS workers_with_unknown_sector,
    COUNT(*) FILTER (WHERE education_group = 'Unknown or missing') AS workers_with_unknown_education
FROM seville_city_worker_cohort_2021
GROUP BY dataset;
