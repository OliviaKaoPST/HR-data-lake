# Source systems & integration design

Goal: one governed HR data lake in Snowflake fed by every system that holds
people data. Recommended source map for a mid-size company:

| Domain | Typical system | What we land in RAW | Integration pattern |
|---|---|---|---|
| Core HRIS | **Workday HCM** | workers, jobs, orgs, positions, compensation, absence | Workday RaaS (Reports-as-a-Service) custom reports on a schedule, or Workday Prism Analytics outbound; SFTP CSV/XML or REST |
| Recruiting | Workday Recruiting or Greenhouse / Ashby | requisitions, candidates, applications, offers | ATS API (Greenhouse Harvest API, Ashby API) incremental by updated_at |
| Payroll | Workday Payroll or ADP Workforce Now | pay results, deductions, tax (aggregated) | SFTP flat files per pay cycle; restrict RAW access, aggregate before MARTS |
| Time & attendance | UKG / Workday Time Tracking | hours, overtime, PTO balances | API or scheduled export |
| Benefits | Benefits admin (e.g. bswift, PlanSource) | enrollments, eligibility | SFTP 834-style extracts |
| Engagement / surveys | Culture Amp, Glint | survey responses (anonymized), participation | Vendor API / export; enforce anonymity thresholds in MARTS |
| Learning | Degreed, Cornerstone, LinkedIn Learning | course completions, skills | API / SFTP |
| Compensation market data | Radford, Mercer, Pave | market benchmarks by job/level/location | Vendor files, annual refresh |
| Identity / IT | Okta, Google Workspace | account status, app access | API; useful for joiner/mover/leaver reconciliation |
| Finance | NetSuite, Workday Financials | cost centers, headcount budget, actuals | API / SFTP; enables workforce-cost marts |
| Collaboration signals | Slack / Microsoft 365 (aggregated only) | meeting load, after-hours activity (team level) | Vendor analytics exports; never individual surveillance |

## Integration tooling options

- **Managed ELT (fastest):** Fivetran or Airbyte connectors for Workday,
  Greenhouse, ADP, NetSuite → Snowflake. Handles incremental syncs, schema
  drift, retries. Cost scales with rows.
- **Native Workday:** RaaS reports + Workday Studio / EIB outbound to SFTP,
  then Snowflake `COPY INTO` from an external stage (S3/GCS/Azure) with
  Snowpipe for auto-ingest.
- **Custom Python:** this repo's `python/load_to_snowflake.py` pattern —
  API pull → pandas → `write_pandas`. Fine for a portfolio project or small
  volumes; add scheduling (Airflow / Snowflake Tasks) for production.

## Modeling rules that make it a "single source of truth"

1. **Conformed employee key:** every source maps to one `employee_id`
   (Workday worker ID as master; ATS candidate IDs link via offer/hire bridge).
2. **Effective dating:** job, org, manager, and pay are history tables
   (valid_from / valid_to), not overwrites — headcount "as of" any date
   must be reproducible.
3. **Metric definitions in code:** headcount, attrition, time-to-fill,
   compa-ratio defined once in MARTS with comments; BI reads marts only.
4. **Governance:** PII masked outside RAW/STAGING (Snowflake masking
   policies), row-access policies by region/HRBP scope, survey anonymity
   threshold (no cuts below n=5), full lineage from mart → raw.
5. **Data quality:** freshness checks per source, uniqueness on keys,
   referential checks (every comp row has an employee), row-count
   reconciliation vs source reports.
