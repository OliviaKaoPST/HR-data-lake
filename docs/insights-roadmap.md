# From Data Lake to Decisions — Insights Roadmap

A data lake only stores data well. Value appears when technical and
non-technical users can see an insight immediately and know what to do next.
This roadmap layers that capability on top of the RAW → STAGING → MARTS
foundation in this repo.

## For non-technical users (HRBPs, TA, managers)

1. **BI dashboards** — Power BI / Tableau connected to
   `mart_headcount_attrition` and `mart_hiring_funnel`. Attrition and
   time-to-fill trends on page one; no SQL required.
2. **Natural-language query** — Snowflake Cortex Analyst or a Copilot agent
   (see `recruiter-agent-spec.md`) so an HRBP can ask "which department has
   the highest attrition?" and get a number plus a chart.
3. **Automated alerts** — attrition crosses a threshold, or a requisition
   stays open past 60 days: email/Slack to the owning HRBP or recruiter.
4. **Anomaly detection** — the system flags "Sales terminations this month
   are 2× the trailing average" before anyone goes looking.

## For technical users (People Analytics, HRIS)

5. **Semantic layer / metric definitions** — headcount, attrition, and
   time-to-fill defined once in the marts, so the whole company argues from
   one number. *(Implemented: `sql/04_marts.sql`.)*
6. **Drill-down paths** — department attrition → level → manager → tenure
   band, to locate exactly where the problem sits.
7. **Data quality checks** — load-time validation for missing keys,
   duplicates, and salary outliers; bad data never reaches the marts.
8. **Access control** — row-level security: salary visible to Total Rewards
   only, HRBPs scoped to their own departments, PII masked outside RAW.

## From insight to next action

9. **Recommendation layer** — not just "Engineering attrition is 18%", but
   "concentrated in L4, 1–2 years tenure, under Manager X" → the next step
   is stay interviews with that team.
10. **What-if simulation** — merit-budget scenarios vs. attrition risk,
    headcount-plan sensitivity analysis.

## Build order

Current state: layer 5 (mart definitions) running in Snowflake on synthetic
data. Highest demo value next: **1 + 2 + 3** — one dashboard, one
natural-language query path, one alert. That combination shows a
non-technical leader the value in under a minute.
