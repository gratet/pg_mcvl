SELECT
    dataset,
    ipf,
    birth_date,
    gender,
    nationality,
    birth_province,
    first_enrollment_province,
    habitual_residence,
    death_date,
    birth_country,
    education_level,
    COUNT(*) as duplicate_count
FROM
    person
GROUP BY
    dataset,
    ipf,
    birth_date,
    gender,
    nationality,
    birth_province,
    first_enrollment_province,
    habitual_residence,
    death_date,
    birth_country,
    education_level
HAVING 
    COUNT(*) > 1
ORDER BY
    dataset,
    ipf,
    birth_date,
    gender,
    nationality,
    birth_province,
    first_enrollment_province,
    habitual_residence,
    death_date,
    birth_country,
    education_level;

--select * from person where ipf='000000001288866'
--select * from person where ipf='000000001301196'
--select * from person where ipf='000000002735988'
