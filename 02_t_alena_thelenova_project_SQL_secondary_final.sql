/**
 * 2. SEKUNDÁRNÍ TABULKA: Ekonomické ukazatele evropských států
 * Cíl: Příprava dat o HDP, GINI a populaci (economies) pro státy Evropy (countries) 
 * v období 2006–2018.
 */

CREATE TABLE t_alena_thelenova_project_sql_secondary_final AS
SELECT
    e."year" AS observation_year,
    e.country,
    COALESCE(c.region_in_world, 'Unknown Europe') AS region_in_world,
    e.gdp,
    e.gini,
    e.population
FROM economies e
JOIN countries c 
    ON e.country = c.country
WHERE 
    c.continent = 'Europe' 
    AND e."year" BETWEEN 2006 AND 2018
ORDER BY 
    observation_year,
    country;