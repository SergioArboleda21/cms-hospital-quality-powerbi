# CMS Hospital Quality & Operational Benchmarking (Power BI & SQL)

An end-to-end Business Intelligence and SQL analytics project examining multi-domain hospital quality risk, emergency department front-door speed vs. inpatient/psychiatric bed-boarding bottlenecks, 30-day unplanned readmissions vs. patient experience (HCAHPS), and facility-level peer variance across public Centers for Medicare & Medicaid Services (CMS) hospital performance data[cite: 15, 16, 17, 18].

> **Interactive Report:** [Download the Power BI Report (.pbix)](https://github.com/SergioArboleda21/cms-hospital-quality-powerbi/releases/download/v1.0/Project2.pbix)  
> **SQL Pipeline Script:** [View T-SQL Transformation & QA Script (`SQLQuery1.sql`)](SQLQuery1.sql)[cite: 24, 25]

---

## Data Source

- **Dataset:** Centers for Medicare & Medicaid Services (CMS) Hospital Quality & Care Compare Public Datasets in `[Project2].[dbo]` — `[Hospital_General_Information_2]`, `[Timely_and_Effective_Care-Hospital]`, `[Unplanned_Hospital_Visits-Hospital]`, `[Complications_and_Deaths-Hospital]`, and `[HCAHPS-Hospital]`[cite: 24].

---

## Executive Snapshot

- **Systemic Multi-Domain Risk:** **28** multi-domain laggard hospitals lagging across **2** clinical domains, generating **800** total worse-than-national measure occurrences (**711** in **Complications & Mortality** and **89** in **30-Day Unplanned Readmissions**) with **64.5%** overall reporting completeness[cite: 18].
- **Emergency Department Throughput & Boarding:** **162.82 min** median overall ED stay (`OP_18a`) versus **156.86 min** median routine stay (`OP_18b`), isolating a **5.97 min** national average boarding gap (`ED Boarding Gap (Min)`) with acute-care outlier spikes exceeding **40–120+ minutes**[cite: 16].
- **Readmissions, Patient Experience & Peer Variance:** Single-select readmission benchmarking (e.g., *Heart Failure 30-Day Readmission Rate*) paired with `REMOVEFILTERS`-isolated HCAHPS experience scores (`X`), state-peer favorable variance rankings, and a `Facility_ID` drillthrough audit matrix[cite: 15, 17].

---

## Architecture & Tech Stack

- **SQL Data Engineering (`SQLQuery1.sql` / T-SQL):**
  - Creates `clean` and `dw` schemas on `Project2` and inspects column metadata across all five raw CMS tables (`sys.tables`, `sys.columns`, `sys.types`)[cite: 24, 25].
  - Builds modular cleaning views (`clean.vw_hospital_general`, `clean.vw_timely_effective_care`, `clean.vw_unplanned_visits`, `clean.vw_complications_deaths`, `clean.vw_hcahps`) using `LTRIM`/`RTRIM`, `UPPER`, `NULLIF` sentinel cleanup (`'Not Available'`, `'Not Applicable'`, `'NULL'`, `''`), `TRY_CAST`, `COALESCE` fallback across HCAHPS score columns, and `Is_Score_Available` / `Is_Star_Rating_Available` flags[cite: 24].
  - Unifies all four clinical domains into `dw.vw_fact_hospital_performance` via `UNION ALL`, populates `dw.Dim_Measure` with `Lower is Better` vs. `Higher is Better` directionality rules, and runs row-count integrity and completeness audits by `Hospital_Type` and `Clinical_Domain`[cite: 24].
- **Semantic Model & DAX:** Organized KPIs and diagnostic calculations into dedicated measure groups (`1 ED Throughput vs. Boarding Bottleneck`, `2 Peer Benchmark & Variance`, `3 Direction-Aware Peer Ranking`, and `4 Systemic Multi-Domain Underperformance`), using `REMOVEFILTERS` on `HCAHPS Experience Score (X)` so single-measure readmission slicing does not blank out patient experience coordinates[cite: 4, 5, 17].
- **Power BI Reporting:** Designed a 4-page interactive report featuring synced global slicers (`Hospital Type`, `Overall Rating`, `State`), single-select `Measure_Name` filtering, quadrant reference lines, conditional variance formatting, and a hidden `Facility_ID` drillthrough audit page[cite: 15, 16, 17, 18].

---

## Core Business Questions & Data-Backed Answers

### 1. Executive Overview — National Risk Footprint & Multi-Domain Laggards
- **Question:** How widespread is worse-than-national clinical performance across U.S. hospitals, which clinical domains drive the most underperformance, and which multi-domain laggard facilities require immediate triage?
- **Answer:** Across **64.5%** reporting completeness, **28 multi-domain laggard hospitals** underperform national benchmarks across **2 clinical domains**, accounting for **800 worse-than-national occurrences**. **Complications & Mortality** drives **88.9% (711)** of those occurrences compared to **30-Day Unplanned Readmissions (89)**, while the priority watchlist flags high-burden acute care facilities such as **ADVENTHEALTH ORLANDO (`FL`, 8 flags)**, **AURORA ST LUKES MEDICAL CENTER (`WI`, 4)**, **CLEVELAND CLINIC (`OH`, 4)**, **COOPER UNIVERSITY HOSPITAL (`NJ`, 4)**, and **TAMPA GENERAL HOSPITAL (`FL`, 4)**[cite: 18].

![Executive Overview](Project2-images-0.jpg)

### 2. ER Throughput & Boarding — Isolating Front-Door Care Speed from Bed-Holding Delays
- **Question:** How much of total emergency department stay time is driven by routine clinical care versus inpatient/psychiatric bed-boarding delays, and how do Acute Care and Critical Access hospitals differ?
- **Answer:** Nationally, **ED Median Stay All (`OP_18a`)** averages **162.82 minutes** compared to **156.86 minutes** for **ED Median Stay Routine (`OP_18b`)**, leaving a **5.97-minute** average **ED Boarding Gap**. Quadrant analysis shows **Critical Access Hospitals** clustering in the fast-throughput, low-boarding quadrant, whereas **Acute Care Hospitals** drive upper-quadrant bottlenecks—such as facility `251302` (**126 min** boarding gap vs. **173 min** routine stay) and `190005` (**41 min** boarding gap + **340 min** routine stay)—separating downstream bed-capacity delays from front-door intake congestion[cite: 16].

![ER Throughput & Boarding](Project2-images-1.jpg)

### 3. Readmissions & Patient Experience — HCAHPS Correlation & State-Peer Variance Leaders
- **Question:** Do higher patient experience (HCAHPS) scores reliably translate into lower 30-day unplanned readmission scores for specific conditions, and which hospitals outperform their state peers most strongly?
- **Answer:** Filtering to **Heart Failure (HF) 30-Day Readmission Rate** shows a nearly flat, slightly negative trend line between `HCAHPS Experience Score (X)` and readmission scores across a wide vertical spread—demonstrating that strong patient communication alone does not eliminate readmission risk without targeted clinical discharge transitions. Meanwhile, state-peer variance benchmarking isolates top favorable performers such as `400120` (**+7.9**), `230017` (**+7.0**), `400118` (**+6.8**), `330399` (**+6.2**), and `390009` (**+6.1**)[cite: 17].

![Readmissions & Patient Experience](Project2-images-2.jpg)

### 4. Facility Drillthrough Audit — Measure-Level Root-Cause & State Peer Benchmarking
- **Question:** For any flagged or benchmarked hospital, how does its score compare against state peers across every individual readmission and complication/mortality measure?
- **Answer:** Drilling through by `Facility_ID` (e.g., **HOSPITAL PAVIA CAGUAS**, `400120`) exposes a hierarchical domain-and-measure audit matrix comparing `Avg Numeric Score` against `Peer Avg Score (State)` with conditional red/teal variance shading. Across populated measures, the facility records **-11.17** overall variance in **30-Day Unplanned Readmissions** (`22.94` vs. `11.77` state peer average) and **-12.06** in **Complications & Mortality** (`19.20` vs. `7.14` state peer average), led by unfavorable gaps in stroke mortality (`-13.96`), hybrid hospital-wide readmissions (`-8.53`), and hybrid mortality (`-8.26`)[cite: 15].

![Facility Drillthrough Audit](Screenshot%202026-12-15%20175340.png)

---

## Recommended Actions (Act Phase)

- **Triage Multi-Domain Watchlist Facilities First:** Focus clinical quality audits on the **28** multi-domain laggard facilities and **Complications & Mortality** measures (**711** worse-than-national flags), using **Page 4** drillthrough to target specific high-variance procedures and mortality indicators[cite: 15, 18].
- **Match Operational Fixes to ED Quadrant Profiles:** Deploy inpatient discharge and psychiatric bed-placement workflows at high-boarding acute care outliers (`ED Boarding Gap (Min)` > **5.97 min**) rather than applying generic front-door triage changes where `OP_18b` speed is already strong[cite: 16].
- **Pair HCAHPS Initiatives with Clinical Care Transitions:** Combine patient communication improvements with structured medication reconciliation and early post-discharge follow-up for heart failure, pneumonia, and COPD cohorts, benchmarking top state-peer variance facilities[cite: 15, 17].
- **Close Reporting Completeness Gaps:** Track improvements from the **64.5%** reporting completeness baseline alongside clinical variance metrics in each subsequent CMS data release[cite: 18].

---

## Repository Structure

```text
cms-hospital-quality-powerbi/
├── README.md
├── LICENSE
├── SQLQuery1.sql
├── Project2-images-0.jpg
├── Project2-images-1.jpg
├── Project2-images-2.jpg
└── Screenshot 2026-12-15 175340.png
