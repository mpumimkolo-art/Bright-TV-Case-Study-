# BrightTV | Audience Analytics & Content Growth Strategy

**An end-to-end business intelligence case study: from viewing behaviour to measurable growth experiments**

**Analyst:** Nompumelelo Mkolo  
**Focus:** Data analytics · Audience segmentation · Executive dashboards · Content strategy · Customer Value Management (CVM)

---

## 1. Project overview

BrightTV is a television and digital viewing analytics case study focused on understanding **who watches, when they watch, and what content drives engagement**. The aim is to translate viewing-session data into commercially relevant recommendations for programming, audience engagement, acquisition and retention.

The project combines an Excel executive dashboard, a structured analytics roadmap and a proposed customer value management (CVM) strategy. Its core principle is to **distinguish observed viewing activity from verified subscriber or revenue growth**.

> **Business question:** How can BrightTV use viewing behaviour to identify high-value audience opportunities, improve weaker viewing periods and design measurable initiatives that could support subscriber growth?

## 2. Business objectives

1. Profile viewing activity by **audience, geography, time and content**.
2. Identify the most engaged segments, channels and time bands.
3. Investigate low-engagement days without mistaking correlation for causation.
4. Translate insights into content, retention, re-engagement and acquisition experiments.
5. Present a clear, executive-ready dashboard and an implementation roadmap.
6. Define data-quality controls and success metrics for future experiments.

## 3. Data and scope

The supplied dashboard reports viewing activity primarily for **January–March 2016**. Five sessions carry into April when timestamps are interpreted in South African Standard Time (SAST); these should not be treated as a full April observation period.

| Measure | Dashboard result | Interpretation |
|---|---:|---|
| Viewing sessions | **9,995** | Recorded session observations |
| Distinct viewer IDs | **4,386** | Unique IDs observed in the extract, not all paying subscribers |
| Total watch time | **1,522.3 hours** | Sum of recorded session viewing time |
| Channels viewed | **17** | Distinct channel/content labels in the extract |
| Average watch time per session | **~9.14 minutes** | 1,522.3 × 60 ÷ 9,995; derived from rounded totals |

**Scope limitation:** Viewing sessions are not subscriptions, billings or revenue. No verified customer acquisition, churn, retention or paid conversion uplift can be calculated from these viewing KPIs alone.

## 4. Key findings

### 4.1 Viewing grew sharply across the observed period

| Month | Watch hours |
|---|---:|
| January 2016 | ~291.2 |
| February 2016 | ~392.2 |
| March 2016 | ~838.8 |

March contributed approximately **55.1%** of the extract's watch hours. This is a descriptive trend, not proof of an acquisition campaign or sustained future growth. Calendar effects, content schedules and the population represented in the extract require review.

### 4.2 Audience concentration creates a targeting opportunity

- **Young adults (20–34):** approximately **54.1%** of total watch hours in the supplied analysis.
- **Gauteng:** approximately **553.6 watch hours**, or **36.4%** of the total.
- **Western Cape:** approximately **300.3 watch hours**.
- **KwaZulu-Natal:** approximately **158.2 watch hours**.

**Business implication:** Prioritise testing relevant content and messaging with strongly represented audiences, while checking whether results persist after normalising by active viewers and exposure.

### 4.3 Afternoon viewing is the strongest time band

- **Afternoon (12:00–17:59 SAST):** approximately **673.9 watch hours**, or **44.3%** of the total.
- Other time bands include morning, prime time, late night and overnight.

**Business implication:** Protect successful afternoon content slots and test programme previews, reminders or complementary content. Sessions are attributed to their **start-time band**, so viewing that spans bands is not split into each band.

### 4.4 Monday is a candidate for a controlled programming test

The supplied analysis reports **~8.8 watch hours per full Monday**. Raw weekday totals can be distorted by unequal numbers of calendar days, audience mix, seasonality and special events.

**Proposed test:** Compare a Monday sports-highlights or music-discovery programme against a matched schedule or eligible control audience. Measure incremental watch minutes per eligible viewer rather than raw totals alone.

### 4.5 Content concentration matters

The executive analysis highlights event-led and live content, including the dataset labels **“ICC Cricket World Cup 2011”** and **“Live Events”**, alongside music-oriented channels such as **Channel O** and **Trace TV**. The top two content labels account for approximately **48.0%** of watch hours.

These are **source dataset labels**, not evidence that the named historical sporting event occurred during the observation period.

## 5. KPI dictionary

| KPI | Definition | Purpose |
|---|---|---|
| Viewing sessions | Count of session records | Activity volume |
| Active viewers | Distinct viewer IDs with eligible sessions | Observed audience reach |
| Watch hours | Sum of valid session durations ÷ 60, where source durations are in minutes | Consumption volume |
| Average watch time per session | Total watch minutes ÷ sessions | Session depth |
| Watch hours per viewer | Total watch hours ÷ distinct eligible viewers | Audience intensity |
| Channel share | Channel watch hours ÷ all eligible watch hours | Content contribution |
| Daypart share | Watch hours assigned to a start-time band ÷ total hours | Scheduling insight |
| Reactivation rate | Reactivated eligible users ÷ targeted eligible users | **Future pilot metric; not observed** |
| Acquisition conversion | New paid subscribers ÷ eligible prospects | **Requires CRM/billing data** |
| Net new subscriptions | New subscriptions − cancellations | **Requires subscription records** |

## 6. Analytics workflow

The accompanying roadmap proposes an **eight-week, seven-stage delivery process**:

1. **Ingest (weeks 1–2):** Confirm source schemas, business questions and data dictionary; load profile and session data into Databricks Delta bronze tables.
2. **Clean (weeks 2–3):** Audit missing identifiers, duplicate sessions and invalid durations; standardise UTC timestamps to SAST.
3. **Transform (weeks 3–4):** Join profile and session data; derive local month, weekday, hour, age band, time band and watch-time measures.
4. **Analyse (weeks 4–6):** Explore WHO, WHEN and WHAT; identify low-engagement periods and competing hypotheses.
5. **Visualise (weeks 6–7):** Develop executive and exploratory dashboard views; reconcile SQL, Excel and dashboard totals.
6. **Present (weeks 7–8):** Summarise evidence, caveats, decisions and proposed interventions for leadership.
7. **Act (week 8):** Agree pilot designs, KPI baselines, owners and review cadence.

**Important distinction:** The roadmap records these as **planned activities**, with ownership and completion status not yet confirmed. It is not evidence that all Databricks SQL pipelines or pilot experiments have been executed.

## 7. Data preparation and quality assurance

### Proposed validation checks

- Compare source and ingested **record counts**.
- Identify missing or invalid **viewer/session keys** and duplicate sessions.
- Review negative, zero or implausible **viewing durations**.
- Convert timestamps consistently to **SAST (UTC+02:00)** before deriving weekdays and time bands.
- Validate profile-to-session **join coverage**, retaining and documenting unmatched records.
- Reconcile total **watch minutes/hours** across source, transformed tables, Excel and dashboards.
- Preserve an **Unknown** category for missing demographics rather than silently assigning a group.
- Keep the January–March analysis separate from small April local-date carryover.

The project roadmap includes quality gates, a risk register and a KPI plan. The supplied roadmap marks the relevant validation measures as **pending**, so these checks should not be represented as independently completed.

## 8. Dashboard walkthrough

The supplied Excel workbook includes the following sheets:

| Worksheet | What it provides |
|---|---|
| **CEO Dashboard** | Full-extract KPI scorecard and executive viewing trends |
| **Viewing Explorer** | Interactive content and scheduling exploration |
| **Province** | Geographic watch hours, sessions and viewer intensity |
| **Summary of Viewing** | Consolidated viewing summaries |
| **Viewing Time** | Time-based viewing patterns |
| **Channels** | Channel and content performance |
| **Gender** | Gender-based audience views |
| **Age and Ethnicity** | Demographic segmentation |
| **Trends and Decisions** | Interpretation and proposed programming actions |
| **Dashboard Filter Data** | Supporting filter and chart data |

**How to explore:** Open the workbook in desktop Excel, review **CEO Dashboard**, then use **Viewing Explorer** to investigate provinces, months, time bands and channels. Check the slicer/report connections if a visual does not respond to a filter. Interpret filtered views separately from the full-extract scorecard.

## 9. Business recommendations

| Priority | Proposed initiative | How to test | Primary success measure |
|---|---|---|---|
| 1 | **Monday content experiment** | Sports highlights or music block versus comparable control programming | Incremental watch minutes per eligible viewer |
| 2 | **Afternoon engagement** | Programme reminders/previews with an opt-in holdout | Incremental return sessions and watch time |
| 3 | **Audience-specific discovery** | Test relevant content recommendations for young-adult segments | Repeat sessions and active-viewer retention |
| 4 | **Gauteng-focused acquisition** | Localised campaigns with tracked attribution and control group | Incremental paid activations and acquisition cost |
| 5 | **At-risk viewer re-engagement** | Consent-based win-back journey after a defined inactivity threshold | Incremental reactivation and 30-day retention |

### Measurement safeguards

- Set baseline, eligibility, treatment and control groups **before launch**.
- Use random assignment where feasible; otherwise document matched comparison groups.
- Measure **incremental** outcomes, not just post-campaign totals.
- Track opt-outs, programme/content rights, promotional spend and other cost or experience guardrails.
- Add billing, subscription and campaign data before claiming paid growth or return on investment.

## 10. Project files and recommended GitHub structure

```text
brighttv-audience-analytics/
├── README.md
├── dashboards/
│   └── Final Excel BrightTV Executive Dashboards  November 2026 2.xlsx
├── project-management/
│   └── BrightTV Project Roadmap  1.xlsx
├── presentations/
│   └── BrightTV CEO Growth Strategy Presentation thee.pptx
├── sql/
│   └── README.md                    # Add verified Databricks SQL scripts if available
└── docs/
    └── data-dictionary.md          # Add source schema and provenance if available
```

This is a **recommended structure**. The `sql/` and `docs/` files are future additions, not included deliverables. Use the original filenames above when uploading, or rename them consistently and update the paths in this README.

## 11. Tools and skills demonstrated

- **Microsoft Excel:** executive dashboards, pivot-based summaries, visualisation and filtered exploration.
- **Business intelligence:** audience segmentation, KPI design, viewing trends, daypart and channel analysis.
- **Analytics project management:** eight-week roadmap, milestones, dependencies, risk tracking and data-quality gates.
- **Executive communication:** concise commercial insights, hypotheses, programme recommendations and decision framing.
- **Databricks SQL / Delta Lake and Power BI:** proposed implementation components in the roadmap, **not claimed as fully executed** solely from the attached workbooks.

## 12. Limitations and responsible use

- The analysed extract is **historical (primarily January–March 2016)**, not a current market forecast.
- **Viewer IDs do not establish paying-subscriber status.** Viewing growth is not proof of subscription growth.
- Demographic and location attributes depend on the source profile data and may be incomplete or unrepresentative.
- Observational comparisons cannot establish that content, geography or time of day *caused* engagement differences.
- No campaign outcome, controlled pilot result, subscriber billing or acquisition cost is established by the attached dashboard alone.
- Publish only data, screenshots and assets you are authorised to share. Remove personally identifiable viewer information and proprietary datasets where required.

## 13. Next steps

1. Finalise a reproducible data dictionary and source-to-dashboard reconciliation.
2. Publish any **verified** SQL transformations and data-quality tests separately.
3. Document the dashboard's filter behaviour and capture approved screenshots.
4. Add CRM, subscription, content-cost and campaign-exposure data.
5. Pilot the highest-priority programming or CVM interventions with controls.
6. Report the observed incremental engagement and commercial outcomes, including null results.

## Project takeaway

> **Viewing analytics tells us where engagement is concentrated and where to investigate. Commercial growth requires testing whether targeted actions increase retained, paying subscribers at an acceptable cost.**

---

