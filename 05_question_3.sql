/**
 * OTÁZKA 3: Která kategorie potravin zdražuje nejpomaleji 
 * (je u ní nejnižší procentuální meziroční nárůst)?
 * Metodika: Výpočet průměrné roční procentuální změny cen jednotlivých potravin.
 */

SELECT
    food_category,
    ROUND(AVG(yearly_growth_pct)::NUMERIC, 2) AS avg_yearly_growth_pct
FROM (
    SELECT
        observation_year,
        item_name AS food_category,
        avg_value AS avg_price,
        LAG(avg_value) OVER (PARTITION BY item_name ORDER BY observation_year) AS prev_price,
        ((avg_value / LAG(avg_value) OVER (PARTITION BY item_name ORDER BY observation_year)) - 1) * 100 AS yearly_growth_pct
    FROM t_alena_thelenova_project_sql_primary_final
    WHERE data_type = 'price'
) AS subquery
WHERE prev_price IS NOT NULL
GROUP BY 
    food_category
ORDER BY 
    avg_yearly_growth_pct ASC;