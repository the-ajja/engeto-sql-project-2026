/**
 * 1. PRIMÁRNÍ TABULKA: Mzdy a ceny potravin v České republice
 * Cíl: Sjednocení dat o mzdách (czechia_payroll) a cenách (czechia_price) 
 * pro období 2006–2018 na roční úrovni.
 */

CREATE TABLE t_alena_thelenova_project_sql_primary_final AS
WITH 
price_source AS (
    SELECT 
        DATE_PART('year', cp.date_from) AS observation_year,
        'price' AS data_type,
        cpc.name AS item_name,
        AVG(cp.value) AS avg_value,
        'CZK' AS unit,
        cpc.price_value,
        cpc.price_unit
    FROM czechia_price cp
    JOIN czechia_price_category cpc
        ON cp.category_code = cpc.code 
    WHERE 
        cp.value IS NOT NULL
        AND cp.region_code IS NOT NULL 
        AND cp.category_code != 212101 -- Vyřazení vína kvůli neúplnosti dat
        AND DATE_PART('year', cp.date_from) BETWEEN 2006 AND 2018
    GROUP BY 
        observation_year,
        cpc.name,
        cpc.price_value,
        cpc.price_unit
),
payroll_source AS (
    SELECT
        cpl.payroll_year AS observation_year,
        'payroll' AS data_type,
        cpib.name AS item_name,
        AVG(cpl.value) AS avg_value,
        'CZK' AS unit,
        NULL::FLOAT AS price_value, 
        NULL::VARCHAR AS price_unit
    FROM czechia_payroll cpl
    JOIN czechia_payroll_industry_branch cpib 
        ON cpl.industry_branch_code = cpib.code
    WHERE 
        cpl.value_type_code = 5958 -- Průměrná hrubá mzda
        AND cpl.calculation_code = 200 -- Přepočtený počet (FTE)
        AND cpl.value IS NOT NULL
        AND cpl.industry_branch_code IS NOT NULL
        AND cpl.payroll_year BETWEEN 2006 AND 2018
    GROUP BY 
        cpl.payroll_year,
        cpib.name
)
SELECT * FROM price_source
UNION ALL
SELECT * FROM payroll_source;
