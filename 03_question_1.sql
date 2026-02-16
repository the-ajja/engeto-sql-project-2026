/**
 * OTÁZKA 1: Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
 * Metodika: Srovnání průměrných mezd v jednotlivých odvětvích meziročně pomocí funkce LAG.
 */

-- 1. Vytvoření pomocného pohledu (vypočítáme růsty jednou pro vždy)
CREATE VIEW v_payroll_growth_calculation AS
SELECT
    observation_year,
    item_name AS industry_branch,
    avg_value AS avg_payroll,
    LAG(avg_value) OVER (PARTITION BY item_name ORDER BY observation_year) AS prev_payroll,
    avg_value - LAG(avg_value) OVER (PARTITION BY item_name ORDER BY observation_year) AS diff_payroll_czk
FROM t_alena_thelenova_project_sql_primary_final
WHERE data_type = 'payroll';

-- 2. Kompletní přehled vývoje (všechny roky a odvětví kromě počátečního 2006)
SELECT *
FROM v_payroll_growth_calculation
WHERE prev_payroll IS NOT NULL
ORDER BY 
	observation_year, 
	industry_branch;

-- 3. Detailní výpis konkrétních případů poklesu
SELECT *
FROM v_payroll_growth_calculation
WHERE diff_payroll_czk < 0
ORDER BY
	industry_branch, 
	observation_year;

-- 4. Statistika kritických let
SELECT 
    observation_year, 
    COUNT(*) AS count_declining_industries
FROM v_payroll_growth_calculation
WHERE diff_payroll_czk < 0
GROUP BY observation_year
ORDER BY count_declining_industries DESC;

-- 5. Analýza stability odvětví
SELECT 
    industry_branch,
    SUM(CASE WHEN diff_payroll_czk < 0 THEN 1 ELSE 0 END) AS count_declines,
    CASE 
        WHEN SUM(CASE WHEN diff_payroll_czk < 0 THEN 1 ELSE 0 END) = 0 THEN 'Stabilní (0 poklesů)'
        ELSE 'Kolísavé'
    END AS stability_status
FROM v_payroll_growth_calculation
WHERE prev_payroll IS NOT NULL
GROUP BY industry_branch
ORDER BY 
	count_declines DESC, 
	industry_branch;

