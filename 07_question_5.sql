/**
 * OTÁZKA 5: Má výška HDP vliv na změny v cenách potravin a mzdách? 
 * Metodika: Propojení meziročního růstu HDP, mezd a cen potravin v ČR.
 */

WITH economic_base AS (
    SELECT
        p.observation_year,
        AVG(CASE WHEN p.data_type = 'price' THEN p.avg_value END) AS avg_price,
        AVG(CASE WHEN p.data_type = 'payroll' THEN p.avg_value END) AS avg_payroll,
        s.gdp
    FROM t_alena_thelenova_project_sql_primary_final p
    JOIN t_alena_thelenova_project_sql_secondary_final s
        ON p.observation_year = s.observation_year
    WHERE s.country = 'Czech Republic'
    GROUP BY 
        p.observation_year, 
        s.gdp
)
SELECT
    observation_year,
    ROUND(((gdp / LAG(gdp) OVER (ORDER BY observation_year)) - 1)::NUMERIC * 100, 2) AS gdp_growth_pct,
    ROUND(((avg_payroll / LAG(avg_payroll) OVER (ORDER BY observation_year)) - 1)::NUMERIC * 100, 2) AS payroll_growth_pct,
    ROUND(((avg_price / LAG(avg_price) OVER (ORDER BY observation_year)) - 1)::NUMERIC * 100, 2) AS price_growth_pct
FROM economic_base
ORDER BY 
    observation_year;