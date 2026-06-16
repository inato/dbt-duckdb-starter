# 📊 Data Refactor - Project Documentation

## 🎯 Executive Summary

Complete refactor of the dbt data architecture to track and optimize Inato's clinical trial activity across four key dimensions: sponsors, sites, patients, and clinical trials.

**Primary objective:** Answer the business question: "For a given sponsor (e.g. Sanofi), which country has the highest enrollment rate?"

**Benefits:**
- 📈 Full visibility into the enrollment pipeline
- 🎯 Reliable, tested KPIs
- ⚡ Performance optimizations (indexed tables)
- 🔍 Data quality enforced by automated tests
- 📊 Dashboard- and BI-ready datasets

---

# 🏢 PRODUCT & BUSINESS SECTION

## 1️⃣ Use Cases & Value

### 📌 Primary use case: Sponsor & Country Performance Analysis

**Business question:** "Which country delivers the best enrollment rate for a sponsor?"

**Direct answer model:** `mart_sponsor_performance_per_country`

**Example (Sanofi):**

```
| Country | Enrollment Rate | Patients Processed | Patients Enrolled | Avg Days |
|---------|-----------------|--------------------|-------------------|----------|
| US      | 45.32%          | 1,245              | 564               | 12.5     |
| DE      | 42.18%          | 856                | 361               | 14.2     |
| FR      | 38.92%          | 742                | 289               | 15.8     |
```

**Decision-making enabled:**
- Identify best-performing geographies per sponsor
- Detect bottlenecks (low-performing countries)
- Optimize site and resource allocation
- Benchmark sponsors against each other

### 🔄 Patient Journey (Enrollment Funnel)

Each patient progresses through three stages inside Inato:

```
[1. PROCESSED] → [2. REVIEWED] → [3. ENROLLED]
```

**Key metrics:**
- Review rate: % of processed patients that are reviewed
- Enrollment rate: % of processed patients that are enrolled
- Average time per stage: process efficiency

### 💡 Key KPIs

| KPI | Formula | Meaning | Goal |
|-----|---------|---------|------|
| Enrollment Rate % | (Enrolled ÷ Processed) × 100 | Overall conversion | Increase |
| Review Rate % | (Reviewed ÷ Processed) × 100 | Validation rate | Increase |
| Days to Enrollment | avg(enrolledAt - processedAt) | Speed to enroll | Decrease |
| Days to Review | avg(reviewedAt - processedAt) | Speed to review | Decrease |
| Patients Volume | COUNT(patients) | Scale of activity | Monitor |
| Number of Trials | COUNT(DISTINCT trial_id) | Portfolio size | Monitor |
| Number of Sites | COUNT(DISTINCT site_id) | Geographic coverage | Monitor |

### Stakeholders & Impacts

- Product: Understand and improve the matching and UX flows
- Business: Sponsor performance, commercial decisions and prioritization
- Operations: SLA tracking, anomaly handling, and escalations

---

## 2️⃣ Dashboards & Visuals (Recommendations)

### Dashboard 1: Executive Summary
- Table: Enrollment rate by sponsor & country (descending)
- Time series: enrollment rate trends
- KPI cards: total volume, average rate, avg days

### Dashboard 2: Sponsor Deep Dive
- Heatmap: enrollment rate by country
- Scatter: volume vs rate to detect outliers
- Funnel chart: processed → reviewed → enrolled

### Dashboard 3: Geographic Overview
- Map: country coloring by enrollment rate
- Ranking: countries by performance
- Year-over-year comparisons

---

# 🔧 TECHNICAL SECTION

## 3️⃣ Data Architecture Overview

We follow a medallion-style layered architecture:

- Staging (`1_staging`) — raw cleaning & standardization
- Intermediate (`2_intermediate`) — business transformations and enrichment
- Marts (`3_marts`) — conformed dimensions, facts, and analytics marts

### Data flow (high-level)

```
Raw Seeds (CSV) → 1_staging (views) → 2_intermediate (tables) → 3_marts (tables) → BI Tools
```

### File structure

```
dbt/
├── dbt_project.yml
├── models/
│   ├── 1_staging/
│   │   └── _models.yml (stg_*)
│   ├── 2_intermediate/
│   │   └── _models.yml (int_*)
│   └── 3_marts/
│       └── _models.yml (dim_, fct_, mart_)
└── seeds/
```

---

## 4️⃣ Model Details

### mart_sponsor_performance
- Granularity: sponsor × site × trial × patient
- Purpose: detailed analytics and auditing
- Key columns: sponsor_id, trial_id, site_id, patient_id, processedAt, reviewedAt, enrolledAt, funnel_stage, flags

### mart_sponsor_performance_per_country
- Granularity: sponsor × country
- Purpose: dashboard-ready KPIs for sponsor-country performance
- Key columns: enrollment_rate_pct, review_rate_pct, total_patients_processed, num_trials, num_sites, avg_days_to_enrollment

---

## 5️⃣ Data Quality & Tests

**Automated tests included:** uniqueness, not-null, relationships (foreign keys), accepted values, range checks.

**Known data issues:**
- Site ID mismatches (e.g. `SITE-si_0345` vs `si_0345`)
- Malformed or missing dates in trials
- Chronology inconsistencies (reviewedAt after enrolledAt)

**Action:** these rows are filtered or normalized in the intermediate layer; failing rows are surfaced via tests.

---

## 6️⃣ Performance & Materialization

- Staging: `view`
- Intermediate: `table`
- Marts: `table` (indexed)

**Suggested indexes:** sponsor_id, country_name, sponsor_id+country_name

**Refresh cadence:** nightly (intermediate then marts)

---

## 7️⃣ Run Guide

```bash
# Seed data
dbt seed

# Run models
dbt run

# Run tests
dbt test

# Generate docs
dbt docs generate
dbt docs serve
```

---

## 8️⃣ BI Integration

- Metabase (recommended for quick dashboards)
- Tableau / Looker for advanced visualizations

---

## 9️⃣ FAQ & Queries

**Q:** Which model answers the primary question?
**A:** `mart_sponsor_performance_per_country` (filter by sponsor_name)

**Q:** How to get the top country for Sanofi?

```sql
SELECT country_name, enrollment_rate_pct
FROM mart_sponsor_performance_per_country
WHERE sponsor_name = 'Sanofi'
ORDER BY enrollment_rate_pct DESC
LIMIT 1;
```

---

_Last updated: 16 June 2026_
