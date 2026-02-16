/**
 * OTÁZKA 2: Kolik je možné si koupit litrů mléka a kilogramů chleba za první (2006) 
 * a poslední (2018) srovnatelné období v dostupných datech cen a mezd?
 */

SELECT 
    observation_year,
    ROUND((avg_payroll / avg_price_bread)::NUMERIC, 0) AS bread_buying_capacity_kg,
    ROUND((avg_payroll / avg_price_milk)::NUMERIC, 0) AS milk_buying_capacity_l
FROM (
    SELECT
        observation_year,
        AVG(CASE WHEN item_name = 'Chléb konzumní kmínový' THEN avg_value END) AS avg_price_bread,
        AVG(CASE WHEN item_name = 'Mléko polotučné pasterované' THEN avg_value END) AS avg_price_milk,
        AVG(CASE WHEN data_type = 'payroll' THEN avg_value END) AS avg_payroll
    FROM t_alena_thelenova_project_sql_primary_final
    WHERE observation_year IN (2006, 2018)
    GROUP BY observation_year 
) AS subquery
ORDER BY 
    observation_year;