/**
 * OTÁZKA 4: Existuje rok, ve kterém byl nárůst cen potravin výrazně vyšší 
 * než růst mezd (větší než 10 %)?
 * Metodika: Výpočet meziročního procentuálního růstu průměrných cen a mezd 
 * a jejich následné porovnání.
 */

WITH annual_summaries AS (
    SELECT
        observation_year,
        AVG(CASE WHEN data_type = 'price' THEN avg_value END) AS avg_price,
        AVG(CASE WHEN data_type = 'payroll' THEN avg_value END) AS avg_payroll
    FROM t_alena_thelenova_project_sql_primary_final
    GROUP BY observation_year
),
growth_calculations AS (
    SELECT
        observation_year,
        ((avg_price / LAG(avg_price) OVER (ORDER BY observation_year)) - 1) * 100 AS price_growth_pct,
        ((avg_payroll / LAG(avg_payroll) OVER (ORDER BY observation_year)) - 1) * 100 AS payroll_growth_pct
    FROM annual_summaries
)
SELECT
    observation_year,
    ROUND(price_growth_pct::NUMERIC, 2) AS price_growth_pct,
    ROUND(payroll_growth_pct::NUMERIC, 2) AS payroll_growth_pct,
    ROUND((price_growth_pct - payroll_growth_pct)::NUMERIC, 2) AS growth_diff
FROM growth_calculations
WHERE price_growth_pct IS NOT NULL
ORDER BY 
    growth_diff DESC;