--DROP MATERIALIZED VIEW IF EXISTS sample_persons;

CREATE MATERIALIZED VIEW sample_persons AS
WITH persons AS (
SELECT 
    p.ipf,
    MAX(CASE WHEN p.dataset = '2021' THEN EXTRACT(YEAR FROM AGE(TIMESTAMP '2021-12-31', p.birth_date)) END) AS age21,
    MAX(CASE WHEN p.dataset = '2019' THEN EXTRACT(YEAR FROM AGE(TIMESTAMP '2019-12-31', p.birth_date)) END) AS age19,
    MAX(CASE WHEN p.dataset = '2013' THEN EXTRACT(YEAR FROM AGE(TIMESTAMP '2013-12-31', p.birth_date)) END) AS age13,
    MAX(CASE WHEN p.dataset = '2008' THEN EXTRACT(YEAR FROM AGE(TIMESTAMP '2008-12-31', p.birth_date)) END) AS age08,
    MAX(CASE WHEN p.dataset = '2021' THEN p.gender END) AS sex21,
    MAX(CASE WHEN p.dataset = '2019' THEN p.gender END) AS sex19,
    MAX(CASE WHEN p.dataset = '2013' THEN p.gender END) AS sex13,
    MAX(CASE WHEN p.dataset = '2008' THEN p.gender END) AS sex08,
    MAX(CASE WHEN p.dataset = '2021' THEN CASE WHEN p.nationality = 'N00' THEN '01' WHEN p.nationality = 'N01' THEN '02' ELSE SUBSTRING(p.nationality FROM 2 FOR 3) END END) AS nation21,
    MAX(CASE WHEN p.dataset = '2019' THEN CASE WHEN p.nationality = 'N00' THEN '01' WHEN p.nationality = 'N01' THEN '02' ELSE SUBSTRING(p.nationality FROM 2 FOR 3) END END) AS nation19,
    MAX(CASE WHEN p.dataset = '2013' THEN CASE WHEN p.nationality = 'N00' THEN '01' WHEN p.nationality = 'N01' THEN '02' ELSE SUBSTRING(p.nationality FROM 2 FOR 3) END END) AS nation13,
    MAX(CASE WHEN p.dataset = '2008' THEN CASE WHEN p.nationality = 'N00' THEN '01' WHEN p.nationality = 'N01' THEN '02' ELSE SUBSTRING(p.nationality FROM 2 FOR 3) END END) AS nation08,
    MAX(CASE WHEN p.dataset = '2021' THEN CASE WHEN p.nationality = 'N00' THEN '1' ELSE '2' END END) AS nation21s,
    MAX(CASE WHEN p.dataset = '2019' THEN CASE WHEN p.nationality = 'N00' THEN '1' ELSE '2' END END) AS nation19s,
    MAX(CASE WHEN p.dataset = '2013' THEN CASE WHEN p.nationality = 'N00' THEN '1' ELSE '2' END END) AS nation13s,
    MAX(CASE WHEN p.dataset = '2008' THEN CASE WHEN p.nationality = 'N00' THEN '1' ELSE '2' END END) AS nation08s,
MAX(CASE WHEN p.dataset = '2021' THEN
    CASE 
        WHEN p.nationality = 'N00' THEN 'Spain'
        WHEN p.nationality IN ('N01', 'N04', 'N10', 'N11', 'N15', 'N16', 'N17', 'N19', 'N20') THEN 'EU+UK'
        WHEN p.nationality IN ('N18', 'N21') THEN 'Others Europeans, Central Asia, Israel & Palestine'
        WHEN p.nationality IN ('N03', 'N06', 'N07', 'N08', 'N09', 'N13', 'N22', 'N26', 'N27') THEN 'Latine America'
        WHEN p.nationality IN ('N12', 'N23') THEN 'Marruecos & rest of Africa'
        WHEN p.nationality IN ('N05', 'N25') THEN 'Rest of World inc.'
        WHEN p.nationality = 'N99' THEN 'no-country stated / Spanish nationality.'
        ELSE 'Other'
    END
END) AS nation21al,

MAX(CASE WHEN p.dataset = '2019' THEN
    CASE 
        WHEN p.nationality = 'N00' THEN 'Spain'
        WHEN p.nationality IN ('N01', 'N04', 'N10', 'N11', 'N15', 'N16', 'N17', 'N19', 'N20') THEN 'EU+UK'
        WHEN p.nationality IN ('N18', 'N21') THEN 'Others Europeans, Central Asia, Israel & Palestine'
        WHEN p.nationality IN ('N03', 'N06', 'N07', 'N08', 'N09', 'N13', 'N22', 'N26', 'N27') THEN 'Latine America'
        WHEN p.nationality IN ('N12', 'N23') THEN 'Marruecos & rest of Africa'
        WHEN p.nationality IN ('N05', 'N25') THEN 'Rest of World inc.'
        WHEN p.nationality = 'N99' THEN 'no-country stated / Spanish nationality.'
        ELSE 'Other'
    END
END) AS nation19al,

MAX(CASE WHEN p.dataset = '2013' THEN
    CASE 
        WHEN p.nationality = 'N00' THEN 'Spain'
        WHEN p.nationality IN ('N01', 'N04', 'N10', 'N11', 'N15', 'N16', 'N17', 'N19', 'N20') THEN 'EU+UK'
        WHEN p.nationality IN ('N18', 'N21') THEN 'Others Europeans, Central Asia, Israel & Palestine'
        WHEN p.nationality IN ('N03', 'N06', 'N07', 'N08', 'N09', 'N13', 'N22', 'N26', 'N27') THEN 'Latine America'
        WHEN p.nationality IN ('N12', 'N23') THEN 'Marruecos & rest of Africa'
        WHEN p.nationality IN ('N05', 'N25') THEN 'Rest of World inc.'
        WHEN p.nationality = 'N99' THEN 'no-country stated / Spanish nationality.'
        ELSE 'Other'
    END
END) AS nation13al,

MAX(CASE WHEN p.dataset = '2008' THEN
    CASE 
        WHEN p.nationality = 'N00' THEN 'Spain'
        WHEN p.nationality IN ('N01', 'N04', 'N10', 'N11', 'N15', 'N16', 'N17', 'N19', 'N20') THEN 'EU+UK'
        WHEN p.nationality IN ('N18', 'N21') THEN 'Others Europeans, Central Asia, Israel & Palestine'
        WHEN p.nationality IN ('N03', 'N06', 'N07', 'N08', 'N09', 'N13', 'N22', 'N26', 'N27') THEN 'Latine America'
        WHEN p.nationality IN ('N12', 'N23') THEN 'Marruecos & rest of Africa'
        WHEN p.nationality IN ('N05', 'N25') THEN 'Rest of World inc.'
        WHEN p.nationality = 'N99' THEN 'no-country stated / Spanish nationality.'
        ELSE 'Other'
    END
END) AS nation08al,

    MAX(CASE WHEN p.dataset = '2021' THEN p.birth_province END) AS bprov21,
    MAX(CASE WHEN p.dataset = '2019' THEN p.birth_province END) AS bprov19,
    MAX(CASE WHEN p.dataset = '2013' THEN p.birth_province END) AS bprov13,
    MAX(CASE WHEN p.dataset = '2008' THEN p.birth_province END) AS bprov08,
    MAX(CASE WHEN p.dataset = '2021' THEN p.first_enrollment_province END) AS feprov21,
    MAX(CASE WHEN p.dataset = '2019' THEN p.first_enrollment_province END) AS feprov19,
    MAX(CASE WHEN p.dataset = '2013' THEN p.first_enrollment_province END) AS feprov13,
    MAX(CASE WHEN p.dataset = '2008' THEN p.first_enrollment_province END) AS feprov08,
    MAX(CASE WHEN p.dataset = '2021' THEN p.habitual_residence END) AS res21,
    MAX(CASE WHEN p.dataset = '2019' THEN p.habitual_residence END) AS res19,
    MAX(CASE WHEN p.dataset = '2013' THEN p.habitual_residence END) AS res13,
    MAX(CASE WHEN p.dataset = '2008' THEN p.habitual_residence END) AS res08,
    MAX(CASE WHEN p.dataset = '2021' THEN CASE WHEN p.birth_country = 'N00' THEN '1' ELSE '2' END END) AS bcount21s,
    MAX(CASE WHEN p.dataset = '2019' THEN CASE WHEN p.birth_country = 'N00' THEN '1' ELSE '2' END END) AS bcount19s,
    MAX(CASE WHEN p.dataset = '2013' THEN CASE WHEN p.birth_country = 'N00' THEN '1' ELSE '2' END END) AS bcount13s,
    MAX(CASE WHEN p.dataset = '2008' THEN CASE WHEN p.birth_country = 'N00' THEN '1' ELSE '2' END END) AS bcount08s,
    MAX(CASE WHEN p.dataset = '2021' THEN CASE WHEN CAST(NULLIF(TRIM(p.education_level), '') AS INTEGER) BETWEEN 44 AND 48 THEN '1' ELSE '2' END END) AS edu21,
    MAX(CASE WHEN p.dataset = '2019' THEN CASE WHEN CAST(NULLIF(TRIM(p.education_level), '') AS INTEGER) BETWEEN 44 AND 48 THEN '1' ELSE '2' END END) AS edu19,
    MAX(CASE WHEN p.dataset = '2013' THEN CASE WHEN CAST(NULLIF(TRIM(p.education_level), '') AS INTEGER) BETWEEN 44 AND 48 THEN '1' ELSE '2' END END) AS edu13,
    MAX(CASE WHEN p.dataset = '2008' THEN CASE WHEN CAST(NULLIF(TRIM(p.education_level), '') AS INTEGER) BETWEEN 44 AND 48 THEN '1' ELSE '2' END END) AS edu08

FROM 
    mcvl.person p
JOIN 
    barcelona_workers_2008_2021 bw ON p.ipf = bw.ipf
WHERE p.dataset IN ('2021', '2019', '2013', '2008')
GROUP BY 
    p.ipf
ORDER BY 
    p.ipf
),
weird AS (
    SELECT 
        ipf
    FROM 
        persons
    WHERE 
        (age21 IS NOT NULL AND age19 IS NULL AND age13 IS NOT NULL) -- 2021, null, 2013, any
        OR (age21 IS NOT NULL AND age19 IS NULL AND age08 IS NOT NULL) -- 2021, null, any, 2008
		OR (age21 IS NOT NULL AND age13 IS NULL AND age08 IS NOT NULL) -- 2021, any, null, 2008
        -- Add other conditions for non-sequential data as needed
),
sample_persons AS (
    SELECT 
        p.*
    FROM 
        persons p
    LEFT JOIN 
        weird w ON p.ipf = w.ipf
    WHERE 
        w.ipf IS NULL -- Excludes non-sequential
)
SELECT 
    * 
FROM 
    sample_persons;


CREATE INDEX ON sample_persons(ipf);
