# CMS Hospital Quality & Operational Benchmarking (Power BI & SQL)

An end-to-end Business Intelligence and SQL analytics project examining multi-domain hospital quality risk, emergency department front-door speed vs. inpatient/psychiatric bed-boarding bottlenecks, 30-day unplanned readmissions vs. patient experience (HCAHPS), and facility-level peer variance across public Centers for Medicare & Medicaid Services (CMS) hospital performance data[cite: 15, 16, 17, 18].

> **Interactive Report:** [Download the Power BI Report (.pbix)](https://github.com/SergioArboleda21/cms-hospital-quality-powerbi/releases/download/v1.0/Project2.pbix)

---

## Data Source

- **Dataset:** Centers for Medicare & Medicaid Services (CMS) Hospital Quality & Care Compare Public Datasets — national hospital directory (`clean vw_hospital_general`), clinical measure metadata (`dw Dim_Measure`), and facility-level performance benchmarks (`dw vw_fact_hospital_performance`) covering Complications & Mortality, 30-Day Unplanned Readmissions, Emergency Department Throughput (`OP_18a` / `OP_18b`), and HCAHPS Patient Experience[cite: 1, 16, 17, 18].

---

## Executive Snapshot

- **Systemic Multi-Domain Risk:** **28** multi-domain laggard hospitals lagging across **2** clinical domains, generating **800** total worse-than-national measure occurrences (**711** in **Complications & Mortality** and **89** in **30-Day Unplanned Readmissions**) with **64.5%** overall reporting completeness[cite: 18].
- **Emergency Department Throughput & Boarding:** **162.82 min** median overall ED stay (`OP_18a`) versus **156.86 min** median routine stay (`OP_18b`), isolating a **5.97 min** national average boarding gap (`ED Boarding Gap (Min)`) with acute-care outlier spikes exceeding **40–120+ minutes**[cite: 16].
- **Readmissions, Patient Experience & Peer Variance:** Single-select readmission benchmarking (e.g., *Heart Failure 30-Day Readmission Rate*) paired with `REMOVEFILTERS`-isolated HCAHPS experience scores (`X`), state-peer favorable variance rankings, and a `Facility_ID` drillthrough audit matrix[cite: 15, 17].

---

## Architecture & Tech Stack

- **SQL Data Engineering (T-SQL / SSMS):** Staged raw CMS hospital and clinical quality files, standardized `Facility_ID` keys to prevent duplicate facility-name collisions, and engineered star-schema dimension and fact views (`clean vw_hospital_general`, `dw Dim_Measure`, `dw vw_fact_hospital_performance`) with data quality and completeness checks[cite: 1, 16, 17, 18].
- **Semantic Model & DAX:** Organized KPIs and diagnostic calculations into dedicated measure groups (`1 ED Throughput vs. Boarding Bottleneck`, `2 Peer Benchmark & Variance`, `3 Direction-Aware Peer Ranking`, and `4 Systemic Multi-Domain Underperformance`), using `REMOVEFILTERS` on `HCAHPS Experience Score (X)` so single-measure readmission slicing does not blank out patient experience coordinates[cite: 4, 5, 17].
- **Power BI Reporting:** Designed a 4-page interactive report featuring synced global slicers (`Hospital Type`, `Overall Rating`, `State`), single-select `Measure_Name` filtering, quadrant reference lines, conditional variance formatting, and a hidden `Facility_ID` drillthrough audit page[cite: 15, 16, 17, 18].

---

## Core Business Questions & Data-Backed Answers

### 1. Executive Overview — National Risk Footprint & Multi-Domain Laggards
- **Question:** How widespread is worse-than-national clinical performance across U.S. hospitals, which clinical domains drive the most underperformance, and which multi-domain laggard facilities require immediate triage?
- **Answer:** Across **64.5%** reporting completeness, **28 multi-domain laggard hospitals** underperform national benchmarks across **2 clinical domains**, accounting for **800 worse-than-national occurrences**. **Complications & Mortality** drives **88.9% (711)** of those occurrences compared to **30-Day Unplanned Readmissions (89)**, while the priority watchlist flags high-burden acute care facilities such as **ADVENTHEALTH ORLANDO (`FL`, 8 flags)**, **AURORA ST LUKES MEDICAL CENTER (`WI`, 4)**, **CLEVELAND CLINIC (`OH`, 4)**, **COOPER UNIVERSITY HOSPITAL (`NJ`, 4)**, and **TAMPA GENERAL HOSPITAL (`FL`, 4)**[cite: 18].

![Executive Overview](Project2-images-0.jpg)

### 2. ER Throughput & Boarding — Isolating Front-Door Care Speed from Bed-Holding Delays
- **
