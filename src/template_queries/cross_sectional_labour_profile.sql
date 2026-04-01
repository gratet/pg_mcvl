-- Template: cross-sectional labour profile by sector and education
-- Replace placeholders and adapt sector grouping rules before execution.

WITH city_cohort AS (
    SELECT *
    FROM {{CITY_COHORT_VIEW}}
),
worker_metrics AS (
    SELECT
        c.dataset,
        c.ipf,
        {{SECTOR_GROUP_EXPRESSION}} AS sector_group,
        {{EDUCATION_GROUP_EXPRESSION}} AS education_group,
        {{TEMPORARY_SHARE_EXPRESSION}} AS temporary_days_share,
        {{CONTINUITY_EXPRESSION}} AS signups_in_year,
        {{EARNINGS_PROXY_EXPRESSION}} AS annual_earnings_proxy
    FROM city_cohort c
)
SELECT
    dataset,
    sector_group,
    education_group,
    COUNT(*) AS workforce_count,
    ROUND(AVG(temporary_days_share), 4) AS mean_temporary_days_share,
    ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY annual_earnings_proxy))::NUMERIC, 2) AS median_earnings_proxy,
    ROUND(AVG(signups_in_year), 2) AS mean_signups_in_year
FROM worker_metrics
GROUP BY dataset, sector_group, education_group
ORDER BY workforce_count DESC;
