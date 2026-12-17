-- 04_marts.sql — business-ready models
-- Grain and metric definitions are documented per mart: one definition
-- of headcount / attrition / time-to-fill for the whole company.

USE DATABASE HR_DATALAKE;
USE SCHEMA MARTS;

-- Grain: one row per employee (current snapshot).
-- Governance: no PII or individual pay in MARTS. full_name stays in
-- RAW/STAGING; base_salary is accessed only through restricted staging
-- views by Total Rewards. Marts expose aggregates only.
CREATE OR REPLACE TABLE dim_employee AS
SELECT
  e.employee_id,
  e.department,
  e.job_title,
  e.job_level,
  e.location,
  e.manager_id,
  e.hire_date,
  e.termination_date,
  e.is_active,
  e.tenure_days
FROM HR_DATALAKE.STAGING.stg_employees e;

-- Grain: one row per department. Headcount = active employees today.
-- Attrition rate = terminations in last 12 months / average headcount proxy.
CREATE OR REPLACE TABLE mart_headcount_attrition AS
SELECT
  d.department,
  COUNT_IF(d.is_active)                                   AS active_headcount,
  COUNT_IF(d.termination_date >= DATEADD('year', -1, CURRENT_DATE()))
                                                        AS terminations_12m,
  ROUND(
    COUNT_IF(d.termination_date >= DATEADD('year', -1, CURRENT_DATE()))
    / NULLIF(COUNT(*), 0) * 100, 1)                     AS attrition_rate_pct,
  ROUND(AVG(d.tenure_days) / 365.0, 2)                    AS avg_tenure_years,
  ROUND(AVG(IFF(d.is_active, c.base_salary, NULL)), 0)  AS avg_base_salary_active
FROM dim_employee d
LEFT JOIN HR_DATALAKE.STAGING.stg_compensation c
  ON c.employee_id = d.employee_id
GROUP BY d.department;

-- Grain: one row per requisition. Time-to-fill = filled_date - opened_date.
CREATE OR REPLACE TABLE mart_hiring_funnel AS
SELECT
  r.requisition_id,
  r.job_title,
  r.department,
  r.status,
  r.days_to_fill,
  COUNT(a.application_id)                               AS applications,
  COUNT_IF(a.stage = 'Interview')                       AS interviews,
  COUNT_IF(a.stage = 'Hired')                           AS hires
FROM HR_DATALAKE.STAGING.stg_requisitions r
LEFT JOIN HR_DATALAKE.STAGING.stg_applications a
  ON a.requisition_id = r.requisition_id
GROUP BY r.requisition_id, r.job_title, r.department, r.status, r.days_to_fill;
