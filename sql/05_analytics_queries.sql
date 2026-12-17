-- 05_analytics_queries.sql — business questions answered from MARTS

USE DATABASE HR_DATALAKE;

-- Q1: Headcount and attrition by department
SELECT * FROM MARTS.mart_headcount_attrition ORDER BY active_headcount DESC;

-- Q2: Average time-to-fill by department (filled reqs only)
SELECT department, ROUND(AVG(days_to_fill), 1) AS avg_days_to_fill, COUNT(*) AS filled_reqs
FROM MARTS.mart_hiring_funnel
WHERE status = 'Filled'
GROUP BY department;

-- Q3: Pay distribution by level (active employees)
SELECT job_level,
       COUNT(*) AS employees,
       ROUND(AVG(base_salary), 0) AS avg_base,
       MIN(base_salary) AS min_base,
       MAX(base_salary) AS max_base
FROM MARTS.dim_employee
WHERE is_active
GROUP BY job_level
ORDER BY job_level;

-- Q4: Span of control (direct reports per manager)
SELECT manager_id, COUNT(*) AS direct_reports
FROM MARTS.dim_employee
WHERE is_active AND manager_id IS NOT NULL
GROUP BY manager_id
ORDER BY direct_reports DESC;
