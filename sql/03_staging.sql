-- 03_staging.sql — cleaned, typed, conformed views over RAW

USE DATABASE HR_DATALAKE;
USE SCHEMA STAGING;

CREATE OR REPLACE VIEW stg_employees AS
SELECT
  employee_id,
  TRIM(full_name)                    AS full_name,
  LOWER(TRIM(email))                 AS email,
  department,
  job_title,
  job_level,
  location,
  manager_id,
  hire_date,
  termination_date,
  employment_type,
  termination_date IS NULL           AS is_active,
  DATEDIFF('day', hire_date, COALESCE(termination_date, CURRENT_DATE())) AS tenure_days
FROM HR_DATALAKE.RAW.raw_employees
QUALIFY ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY loaded_at DESC) = 1;

CREATE OR REPLACE VIEW stg_compensation AS
SELECT
  employee_id,
  base_salary,
  currency,
  effective_date
FROM HR_DATALAKE.RAW.raw_compensation
QUALIFY ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY effective_date DESC) = 1;

CREATE OR REPLACE VIEW stg_requisitions AS
SELECT
  requisition_id,
  job_title,
  department,
  opened_date,
  filled_date,
  status,
  DATEDIFF('day', opened_date, filled_date) AS days_to_fill
FROM HR_DATALAKE.RAW.raw_requisitions;

CREATE OR REPLACE VIEW stg_applications AS
SELECT application_id, requisition_id, candidate_id, stage, applied_date
FROM HR_DATALAKE.RAW.raw_applications;
