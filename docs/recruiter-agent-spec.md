# Recruiter Agent on Microsoft Copilot Studio — Design Spec

Status: design spec (not yet built). Companion to the HR data lake in this
repo: the agent answers recruiting questions from governed Snowflake marts
and takes recruiting actions through ATS/calendar connectors.

## 1. Purpose and boundaries

**Purpose:** a recruiting assistant for recruiters and hiring managers that
removes administrative work — JD drafting, intake organization, interview
scheduling, pipeline status, interviewer briefing packs, and recruiting
metrics Q&A.

**Hard boundaries (written into agent instructions):**
- Never makes or recommends hire/reject decisions.
- Never ranks or scores candidates for selection. Summaries are factual
  (experience, skills stated on resume), not evaluative rankings.
- All candidate-facing communication requires human approval before sending.
- Salary-band information is only returned to users with compensation access.

## 2. Architecture (Copilot Studio components)

| Component | Design |
|---|---|
| Instructions | Role, audience, boundaries above, tone, escalation to human recruiter |
| Knowledge | SharePoint: recruiting SOPs, JD templates, interview rubrics, comp-band policy (permission-trimmed), benefits FAQ |
| Tools | ATS custom connector (Greenhouse/Ashby/Workday Recruiting REST API): pipeline lookup, requisition status; Outlook/Teams connectors: scheduling, invites; Agent flows: new-req → JD draft → recruiter review; Snowflake mart query tool (via API/MCP) for metrics |
| Topics | Intake questionnaire, offer-approval steps, scheduling rules — fixed, auditable flows |
| Channels | Microsoft Teams, Microsoft 365 Copilot |
| Orchestration | Generative orchestration for Q&A; classic topics for regulated steps |

## 3. Core use cases (v1)

1. **JD drafting** — from intake notes + template + level guidelines → draft
   for recruiter edit. Never auto-posts.
2. **Pipeline status** — "How is req R001 doing?" → stage counts, aging,
   next actions from ATS.
3. **Interview scheduling** — proposes slots from calendars, sends invites
   after recruiter confirms, handles reschedules.
4. **Interviewer briefing pack** — JD, rubric, candidate resume summary,
   logistics, assembled into one Teams message/doc.
5. **Metrics Q&A** — time-to-fill, funnel conversion, source mix from
   Snowflake MARTS (single definitions, see `sql/04_marts.sql`).

## 4. Compliance design

- **Human-in-the-loop:** every external action and candidate communication
  is approved by a recruiter; the agent drafts, humans send/decide.
- **NYC Local Law 144:** if any AEDT (automated employment decision tool)
  function is ever added, it requires an annual bias audit and candidate
  notice before use. V1 deliberately excludes screening/ranking to stay
  outside AEDT scope.
- **EU AI Act:** recruitment AI is high-risk; v1 scope (admin + information)
  plus audit logging, transparency to users, and human oversight are the
  control set. Regional legal review before EU rollout.
- **Data protection:** candidate PII stays in ATS/Snowflake RAW with masking;
  agent logs retained per company policy; DLP policies restrict connectors.

## 5. Scaling to a global team

- **Environments:** Dev / Test / Prod Power Platform environments; agent
  packaged as a solution for ALM (versioning, promotion, rollback). No
  direct edits in Prod.
- **One core agent, regional variants:** shared instructions/tools; per-region
  knowledge sources (local labor law, comp bands, language) and topic
  overrides. Never fork the whole agent per country.
- **Access & cost governance:** Entra ID groups per region/role; Copilot
  Studio message consumption monitored in admin center with per-region
  budgets before global rollout.
- **Rollout:** pilot in one region → measure time-to-schedule, recruiter
  hours saved, adoption, answer accuracy → fix → expand region by region
  with a center of excellence owning versions, training, and support.
- **Quality:** evaluation set of representative recruiter questions per
  region/language; regression-test before each promotion to Prod.

## 6. Success metrics

- Recruiter admin hours saved per requisition
- Time-to-schedule (req approved → first interview booked)
- JD draft acceptance rate (edit distance to final)
- Agent answer accuracy on evaluation set; escalation rate
- Adoption: weekly active recruiters / total recruiters, by region

## 7. Roadmap

- v1: JD drafting, pipeline status, scheduling, briefing packs, metrics Q&A
- v2: candidate communication drafts with approval workflow; intake agent
  flow; multilingual knowledge per region
- v3: proactive nudges (stale pipeline, aging reqs) via triggers; Snowflake
  Cortex natural-language metrics; only then evaluate any screening-adjacent
  features with full AEDT/EU AI Act compliance work
