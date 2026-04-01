-- Template: staged longitudinal benchmark panel
-- Replace placeholders and adapt the staged views to the target study.

CREATE MATERIALIZED VIEW {{ELIGIBLE_VIEW}} AS
SELECT DISTINCT ipf
FROM mcvl.enrollment
WHERE dataset BETWEEN {{START_YEAR}} AND {{END_YEAR}}
  AND {{ELIGIBILITY_CONDITION}};

CREATE MATERIALIZED VIEW {{PERSON_VIEW}} AS
SELECT
    p.ipf,
    {{PERSON_VARIABLES}}
FROM mcvl.person p
JOIN {{ELIGIBLE_VIEW}} e
    ON e.ipf = p.ipf
WHERE p.dataset IN ({{BENCHMARK_YEARS}});

CREATE MATERIALIZED VIEW {{FINAL_VIEW}} AS
SELECT
    p.*,
    {{JOINED_DERIVED_VARIABLES}}
FROM {{PERSON_VIEW}} p
LEFT JOIN {{TAX_VIEW}} t ON t.ipf = p.ipf
LEFT JOIN {{GROUPS_VIEW}} g ON g.ipf = p.ipf
LEFT JOIN {{AREAS_VIEW}} a ON a.ipf = p.ipf;
