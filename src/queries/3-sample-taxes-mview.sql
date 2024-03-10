CREATE MATERIALIZED VIEW sample_tax AS
WITH sample_persons AS (
    SELECT s.* 
    FROM sample_persons s 
), tax21 AS (
    SELECT t.ipf, 
    	MAX(t.family_status) AS family21,
        MAX(progeny_under3) AS pro321, 
        MAX(progeny_total) AS prot21,
        MAX(ancestors_75) AS anc7521, 
        MAX(ancestors_total) AS anct21,
        (MAX(disabled_progeny_33_65) + MAX(disabled_progeny_over_65)) AS dpro21,
        (MAX(disabled_ancestors_33_65) + MAX(disabled_ancestors_over_65)) AS danc21,
        SUM(monetary_retribution_noil + monetary_retribution_il) AS money21
    FROM mcvl.tax_data t
    JOIN sample_persons p ON t.ipf = p.ipf
    WHERE t.dataset = '2021'
    GROUP BY t.ipf
), tax19 AS (
    SELECT t.ipf, 
    	MAX(t.family_status) AS family19,
        MAX(progeny_under3) AS pro319, 
        MAX(progeny_total) AS prot19,
        MAX(ancestors_75) AS anc7519, 
        MAX(ancestors_total) AS anct19,
        (MAX(disabled_progeny_33_65) + MAX(disabled_progeny_over_65)) AS dpro19,
        (MAX(disabled_ancestors_33_65) + MAX(disabled_ancestors_over_65)) AS danc19,
        SUM(monetary_retribution_noil + monetary_retribution_il) AS money19
    FROM mcvl.tax_data t
    JOIN sample_persons p ON t.ipf = p.ipf
    WHERE t.dataset = '2019'
    GROUP BY t.ipf
), tax13 AS (
    SELECT t.ipf, 
    	MAX(t.family_status) AS family13,
        MAX(progeny_under3) AS pro313, 
        MAX(progeny_total) AS prot13,
        MAX(ancestors_75) AS anc7513, 
        MAX(ancestors_total) AS anct13,
        (MAX(disabled_progeny_33_65) + MAX(disabled_progeny_over_65)) AS dpro13,
        (MAX(disabled_ancestors_33_65) + MAX(disabled_ancestors_over_65)) AS danc13,
        SUM(monetary_retribution) AS money13
    FROM mcvl.tax_data t
    JOIN sample_persons p ON t.ipf = p.ipf
    WHERE t.dataset = '2013'
    GROUP BY t.ipf
), tax08 AS (
    SELECT t.ipf, 
    	MAX(t.family_status) AS family08,
        MAX(progeny_under3) AS pro308, 
        MAX(progeny_total) AS prot08,
        MAX(ancestors_75) AS anc7508, 
        MAX(ancestors_total) AS anct08,
        (MAX(disabled_progeny_33_65) + MAX(disabled_progeny_over_65)) AS dpro08,
        (MAX(disabled_ancestors_33_65) + MAX(disabled_ancestors_over_65)) AS danc08,
        SUM(monetary_retribution) AS money08
    FROM mcvl.tax_data t
    JOIN sample_persons p ON t.ipf = p.ipf
    WHERE t.dataset = '2008'
    GROUP BY t.ipf
),final_aggregate AS (
    SELECT 
        s.ipf,
        t21.family21, t21.pro321, t21.prot21, t21.anc7521, t21.anct21, t21.dpro21, t21.danc21, t21.money21,
        t19.family19, t19.pro319, t19.prot19, t19.anc7519, t19.anct19, t19.dpro19, t19.danc19, t19.money19,
        t13.family13, t13.pro313, t13.prot13, t13.anc7513, t13.anct13, t13.dpro13, t13.danc13, t13.money13,
        t08.family08, t08.pro308, t08.prot08, t08.anc7508, t08.anct08, t08.dpro08, t08.danc08, t08.money08
    FROM 
        sample_persons s
    LEFT JOIN tax21 t21 ON s.ipf = t21.ipf
    LEFT JOIN tax19 t19 ON s.ipf = t19.ipf
    LEFT JOIN tax13 t13 ON s.ipf = t13.ipf
    LEFT JOIN tax08 t08 ON s.ipf = t08.ipf
)
SELECT * FROM final_aggregate;

CREATE INDEX ON sample_tax (ipf);
