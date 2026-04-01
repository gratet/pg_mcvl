CREATE MATERIALIZED VIEW pension_summary AS
WITH pension AS (
    SELECT 
        ipf,
        SUM(CASE WHEN year = 2021 THEN monthly_effective ELSE 0 END)*14 AS moneypension21,
        SUM(CASE WHEN year = 2019 THEN monthly_effective ELSE 0 END)*14 AS moneypension19,
        SUM(CASE WHEN year = 2013 THEN monthly_effective ELSE 0 END)*14 AS moneypension13,
        SUM(CASE WHEN year = 2008 THEN monthly_effective ELSE 0 END)*14 AS moneypension08
    FROM 
        mcvl.pension
    WHERE 
        year IN (2021, 2019, 2013, 2008) AND dataset = '2021'
    GROUP BY 
        ipf
)
SELECT 
    per.ipf,
    pen.moneypension21,
    pen.moneypension19,
    pen.moneypension13,
    pen.moneypension08
FROM 
    pension pen
INNER JOIN 
    sample_persons per ON pen.ipf = per.ipf;
--where per.ipf = '000000000004803';

CREATE INDEX idx_pension_summary_ipf ON pension_summary(ipf);
