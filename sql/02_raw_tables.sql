-- 02_raw_tables.sql — landing tables + small synthetic seed
-- In production these are loaded from HRIS / ATS / comp / LMS exports.
-- Seed rows below are entirely fictional.

USE DATABASE HR_DATALAKE;
USE SCHEMA RAW;

CREATE OR REPLACE TABLE raw_employees (
  employee_id     STRING,
  full_name       STRING,
  email           STRING,
  department      STRING,
  job_title       STRING,
  job_level       STRING,
  location        STRING,
  manager_id      STRING,
  hire_date       DATE,
  termination_date DATE,
  employment_type STRING,
  source_system   STRING,
  loaded_at       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE raw_compensation (
  employee_id   STRING,
  base_salary   NUMBER(12,2),
  currency      STRING,
  effective_date DATE,
  source_system STRING,
  loaded_at     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE raw_requisitions (
  requisition_id STRING,
  job_title      STRING,
  department     STRING,
  opened_date    DATE,
  filled_date    DATE,
  status         STRING,
  source_system  STRING,
  loaded_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE raw_applications (
  application_id STRING,
  requisition_id STRING,
  candidate_id   STRING,
  stage          STRING,
  applied_date   DATE,
  source_system  STRING,
  loaded_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

INSERT INTO raw_employees
  (employee_id, full_name, email, department, job_title, job_level, location,
   manager_id, hire_date, termination_date, employment_type, source_system)
VALUES
  ('E001','Ava Chen','ava@example.com','Engineering','Software Engineer','L4','San Jose','E010','2023-03-01',NULL,'Full-time','HRIS'),
  ('E002','Ben Ortiz','ben@example.com','Engineering','Data Engineer','L5','San Jose','E010','2022-07-15',NULL,'Full-time','HRIS'),
  ('E003','Cara Liu','cara@example.com','People','HR Business Partner','L5','New York','E011','2024-01-08',NULL,'Full-time','HRIS'),
  ('E004','Dan Kim','dan@example.com','Sales','Account Executive','L4','Austin','E012','2023-09-01','2025-06-30','Full-time','HRIS'),
  ('E005','Eve Novak','eve@example.com','People','People Analyst','L4','New York','E011','2024-05-20',NULL,'Full-time','HRIS'),
  ('E006','Finn Ross','finn@example.com','Engineering','QA Engineer','L3','Remote','E010','2025-02-03',NULL,'Contract','HRIS');

INSERT INTO raw_compensation (employee_id, base_salary, currency, effective_date, source_system)
VALUES
  ('E001',165000,'USD','2025-01-01','COMP'),
  ('E002',185000,'USD','2025-01-01','COMP'),
  ('E003',150000,'USD','2025-01-01','COMP'),
  ('E004',120000,'USD','2025-01-01','COMP'),
  ('E005',130000,'USD','2025-01-01','COMP'),
  ('E006',95000,'USD','2025-01-01','COMP');

INSERT INTO raw_requisitions (requisition_id, job_title, department, opened_date, filled_date, status, source_system)
VALUES
  ('R001','Software Engineer','Engineering','2025-01-05','2025-02-20','Filled','ATS'),
  ('R002','People Analyst','People','2025-03-01',NULL,'Open','ATS'),
  ('R003','Account Executive','Sales','2025-04-10','2025-05-15','Filled','ATS');

INSERT INTO raw_applications (application_id, requisition_id, candidate_id, stage, applied_date, source_system)
VALUES
  ('A001','R001','C001','Hired','2025-01-10','ATS'),
  ('A002','R001','C002','Interview','2025-01-12','ATS'),
  ('A003','R002','C003','Screen','2025-03-05','ATS'),
  ('A004','R003','C004','Hired','2025-04-15','ATS');
