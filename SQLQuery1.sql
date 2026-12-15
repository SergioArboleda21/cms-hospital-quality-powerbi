
use Project2


-- Complications_and_Deaths-Hospital
SELECT *
FROM [dbo].[Complications_and_Deaths-Hospital]

-- HCAHPS-Hospital
SELECT Top 100 *
  FROM [dbo].[HCAHPS-Hospital]

-- Hospital_General_Information_2
SELECT Top 100 *
  FROM [dbo].[Hospital_General_Information_2]

-- Timely_and_Effective_Care-Hospital
SELECT Top 100 *
FROM [dbo].[Timely_and_Effective_Care-Hospital]

-- Unplanned_Hospital_Visits-Hospital
SELECT Top 100 *
FROM [dbo].[Unplanned_Hospital_Visits-Hospital]


-- Step 1: Create the clean and dw Schemas


IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'clean')
    EXEC('CREATE SCHEMA clean;');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dw')
    EXEC('CREATE SCHEMA dw;');
GO

-- Step 2: Inspect Exact Columns & Missing/Dirty Values


-- 1. Exact column inventory across all five raw tables
SELECT
    t.name      AS Raw_Table,
    c.column_id AS Col_Pos,
    c.name      AS Column_Name,
    ty.name     AS Data_Type
FROM sys.tables t
INNER JOIN sys.columns c
    ON t.object_id = c.object_id
INNER JOIN sys.types ty
    ON c.user_type_id = ty.user_type_id
WHERE t.name IN (
    'Hospital_General_Information_2',
    'Timely_and_Effective_Care-Hospital',
    'Unplanned_Hospital_Visits-Hospital',
    'Complications_and_Deaths-Hospital',
    'HCAHPS-Hospital'
)
ORDER BY t.name, c.column_id;
GO

-- Step 3: Build Modular Cleaning Views (clean.vw_*)

-- 3.1 Hospital Master (clean.vw_hospital_general)

CREATE OR ALTER VIEW clean.vw_hospital_general AS
WITH Normalized AS (
    SELECT
        LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20))))              AS Facility_ID,
        LTRIM(RTRIM(CAST(Facility_Name AS VARCHAR(255))))           AS Facility_Name,
        LTRIM(RTRIM(CAST(City_Town AS VARCHAR(100))))               AS City_Town,
        UPPER(LTRIM(RTRIM(CAST(State AS VARCHAR(10)))))             AS State_Code,
        LTRIM(RTRIM(CAST(ZIP_Code AS VARCHAR(20))))                AS ZIP_Code,
        LTRIM(RTRIM(CAST(County_Parish AS VARCHAR(100))))           AS County_Name,
        LTRIM(RTRIM(CAST(Hospital_Type AS VARCHAR(150))))           AS Hospital_Type,
        LTRIM(RTRIM(CAST(Hospital_Ownership AS VARCHAR(150))))      AS Hospital_Ownership,
        LTRIM(RTRIM(CAST(Emergency_Services AS VARCHAR(50))))       AS Emergency_Services_Flag,
        NULLIF(NULLIF(NULLIF(NULLIF(
            LTRIM(RTRIM(CAST(Hospital_overall_rating AS VARCHAR(50)))),
            'Not Available'), 'Not Applicable'), 'NULL'), '')      AS Star_Rating_Clean_Str
    FROM dbo.[Hospital_General_Information_2]
    WHERE Facility_ID IS NOT NULL
      AND LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20)))) <> ''
)
SELECT
    Facility_ID,
    Facility_Name,
    City_Town,
    State_Code,
    ZIP_Code,
    County_Name,
    Hospital_Type,
    Hospital_Ownership,
    Emergency_Services_Flag,
    TRY_CAST(Star_Rating_Clean_Str AS INT)                          AS Overall_CMS_Star_Rating,
    CASE WHEN TRY_CAST(Star_Rating_Clean_Str AS INT) IS NOT NULL
         THEN 1 ELSE 0 END                                          AS Is_Star_Rating_Available
FROM Normalized;
GO


-- 3.2 Timely & Effective Care (clean.vw_timely_effective_care)

CREATE OR ALTER VIEW clean.vw_timely_effective_care AS
WITH Normalized AS (
    SELECT
        LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20))))              AS Facility_ID,
        LTRIM(RTRIM(CAST(Measure_ID AS VARCHAR(100))))              AS Measure_ID,
        LTRIM(RTRIM(CAST(Measure_Name AS VARCHAR(500))))            AS Measure_Name,
        NULLIF(NULLIF(NULLIF(NULLIF(
            LTRIM(RTRIM(CAST(Score AS VARCHAR(100)))),
            'Not Available'), 'Not Applicable'), 'NULL'), '')      AS Score_Clean_Str,
        TRY_CAST(Start_Date AS DATE)                                AS Start_Date,
        TRY_CAST(End_Date AS DATE)                                  AS End_Date
    FROM dbo.[Timely_and_Effective_Care-Hospital]
    WHERE Facility_ID IS NOT NULL
      AND LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20)))) <> ''
)
SELECT
    Facility_ID,
    CAST('Emergency Department & Timely Care' AS VARCHAR(60))        AS Clinical_Domain,
    Measure_ID,
    Measure_Name,
    TRY_CAST(Score_Clean_Str AS FLOAT)                              AS Numeric_Score,
    CAST(NULL AS VARCHAR(100))                                      AS Compared_to_National,
    CASE WHEN TRY_CAST(Score_Clean_Str AS FLOAT) IS NOT NULL
         THEN 1 ELSE 0 END                                          AS Is_Score_Available,
    Start_Date,
    End_Date
FROM Normalized;
GO

-- 3.3 Unplanned Hospital Visits (clean.vw_unplanned_visits)

CREATE OR ALTER VIEW clean.vw_unplanned_visits AS
WITH Normalized AS (
    SELECT
        LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20))))              AS Facility_ID,
        LTRIM(RTRIM(CAST(Measure_ID AS VARCHAR(100))))              AS Measure_ID,
        LTRIM(RTRIM(CAST(Measure_Name AS VARCHAR(500))))            AS Measure_Name,
        NULLIF(NULLIF(NULLIF(NULLIF(
            LTRIM(RTRIM(CAST(Compared_to_National AS VARCHAR(100)))),
            'Not Available'), 'Not Applicable'), 'NULL'), '')      AS Compared_to_National,
        NULLIF(NULLIF(NULLIF(NULLIF(
            LTRIM(RTRIM(CAST(Score AS VARCHAR(100)))),
            'Not Available'), 'Not Applicable'), 'NULL'), '')      AS Score_Clean_Str,
        TRY_CAST(Start_Date AS DATE)                                AS Start_Date,
        TRY_CAST(End_Date AS DATE)                                  AS End_Date
    FROM dbo.[Unplanned_Hospital_Visits-Hospital]
    WHERE Facility_ID IS NOT NULL
      AND LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20)))) <> ''
)
SELECT
    Facility_ID,
    CAST('30-Day Unplanned Readmissions' AS VARCHAR(60))        AS Clinical_Domain,
    Measure_ID,
    Measure_Name,
    TRY_CAST(Score_Clean_Str AS FLOAT)                              AS Numeric_Score,
    Compared_to_National,
    CASE WHEN TRY_CAST(Score_Clean_Str AS FLOAT) IS NOT NULL
         THEN 1 ELSE 0 END                                          AS Is_Score_Available,
    Start_Date,
    End_Date
FROM Normalized;
GO

-- 3.4 Complications & Deaths (clean.vw_complications_deaths)

CREATE OR ALTER VIEW clean.vw_complications_deaths AS
WITH Normalized AS (
    SELECT
        LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20))))              AS Facility_ID,
        LTRIM(RTRIM(CAST(Measure_ID AS VARCHAR(100))))              AS Measure_ID,
        LTRIM(RTRIM(CAST(Measure_Name AS VARCHAR(500))))            AS Measure_Name,
        NULLIF(NULLIF(NULLIF(NULLIF(
            LTRIM(RTRIM(CAST(Compared_to_National AS VARCHAR(100)))),
            'Not Available'), 'Not Applicable'), 'NULL'), '')      AS Compared_to_National,
        NULLIF(NULLIF(NULLIF(NULLIF(
            LTRIM(RTRIM(CAST(Score AS VARCHAR(100)))),
            'Not Available'), 'Not Applicable'), 'NULL'), '')      AS Score_Clean_Str,
        TRY_CAST(Start_Date AS DATE)                                AS Start_Date,
        TRY_CAST(End_Date AS DATE)                                  AS End_Date
    FROM dbo.[Complications_and_Deaths-Hospital]
    WHERE Facility_ID IS NOT NULL
      AND LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20)))) <> ''
)
SELECT
    Facility_ID,
    CAST('Complications & Mortality' AS VARCHAR(60))              AS Clinical_Domain,
    Measure_ID,
    Measure_Name,
    TRY_CAST(Score_Clean_Str AS FLOAT)                              AS Numeric_Score,
    Compared_to_National,
    CASE WHEN TRY_CAST(Score_Clean_Str AS FLOAT) IS NOT NULL
         THEN 1 ELSE 0 END                                          AS Is_Score_Available,
    Start_Date,
    End_Date
FROM Normalized;
GO

-- 3.5 HCAHPS Patient Survey (clean.vw_hcahps)

CREATE OR ALTER VIEW clean.vw_hcahps AS
WITH Normalized AS (
    SELECT
        LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20))))              AS Facility_ID,
        LTRIM(RTRIM(CAST(HCAHPS_Measure_ID AS VARCHAR(100))))      AS Measure_ID,
        LTRIM(RTRIM(CAST(HCAHPS_Question AS VARCHAR(500))))        AS Measure_Name,
        COALESCE(
            TRY_CAST(NULLIF(NULLIF(LTRIM(RTRIM(CAST(HCAHPS_Answer_Percent AS VARCHAR(50)))), 'Not Available'), 'Not Applicable') AS FLOAT),
            TRY_CAST(NULLIF(NULLIF(LTRIM(RTRIM(CAST(HCAHPS_Linear_Mean_Value AS VARCHAR(50)))), 'Not Available'), 'Not Applicable') AS FLOAT),
            TRY_CAST(NULLIF(NULLIF(LTRIM(RTRIM(CAST(Patient_Survey_Star_Rating AS VARCHAR(50)))), 'Not Available'), 'Not Applicable') AS FLOAT)
        )                                                           AS Numeric_Score,
        TRY_CAST(Start_Date AS DATE)                                AS Start_Date,
        TRY_CAST(End_Date AS DATE)                                  AS End_Date
    FROM dbo.[HCAHPS-Hospital]
    WHERE Facility_ID IS NOT NULL
      AND LTRIM(RTRIM(CAST(Facility_ID AS VARCHAR(20)))) <> ''
)
SELECT
    Facility_ID,
    CAST('Patient Experience (HCAHPS)' AS VARCHAR(60))              AS Clinical_Domain,
    Measure_ID,
    Measure_Name,
    Numeric_Score,
    CAST(NULL AS VARCHAR(100))                                      AS Compared_to_National,
    CASE WHEN Numeric_Score IS NOT NULL THEN 1 ELSE 0 END           AS Is_Score_Available,
    Start_Date,
    End_Date
FROM Normalized;
GO

-- Step 4: Unify via UNION ALL & Build dw.Dim_Measure

CREATE OR ALTER VIEW dw.vw_fact_hospital_performance AS
SELECT
    Facility_ID, Clinical_Domain, Measure_ID, Measure_Name,
    Numeric_Score, Compared_to_National, Is_Score_Available, Start_Date, End_Date
FROM clean.vw_timely_effective_care

UNION ALL

SELECT
    Facility_ID, Clinical_Domain, Measure_ID, Measure_Name,
    Numeric_Score, Compared_to_National, Is_Score_Available, Start_Date, End_Date
FROM clean.vw_unplanned_visits

UNION ALL

SELECT
    Facility_ID, Clinical_Domain, Measure_ID, Measure_Name,
    Numeric_Score, Compared_to_National, Is_Score_Available, Start_Date, End_Date
FROM clean.vw_complications_deaths

UNION ALL

SELECT
    Facility_ID, Clinical_Domain, Measure_ID, Measure_Name,
    Numeric_Score, Compared_to_National, Is_Score_Available, Start_Date, End_Date
FROM clean.vw_hcahps;
GO

IF OBJECT_ID('dw.Dim_Measure', 'U') IS NOT NULL DROP TABLE dw.Dim_Measure;
CREATE TABLE dw.Dim_Measure (
    Measure_ID      VARCHAR(100) NOT NULL PRIMARY KEY,
    Clinical_Domain VARCHAR(60)  NOT NULL,
    Directionality  VARCHAR(25)  NOT NULL -- 'Lower is Better' or 'Higher is Better'
);
GO

WITH DistinctMeasures AS (
    SELECT DISTINCT Measure_ID, Clinical_Domain
    FROM dw.vw_fact_hospital_performance
    WHERE Measure_ID IS NOT NULL AND Measure_ID <> ''
)
INSERT INTO dw.Dim_Measure (Measure_ID, Clinical_Domain, Directionality)
SELECT
    Measure_ID,
    Clinical_Domain,
    CASE
    WHEN Clinical_Domain IN ('30-Day Unplanned Readmissions', 'Complications & Mortality')
         THEN 'Lower is Better'
    WHEN Clinical_Domain = 'Emergency Department & Timely Care'
         AND (
             Measure_ID LIKE 'OP_18%'
             OR Measure_ID IN ('OP_22', 'OP_40', 'SAFE_USE_OF_OPIOIDS', 'IP_ExRad')
             OR Measure_ID LIKE 'HH_%'
         )
         THEN 'Lower is Better'
    WHEN Clinical_Domain = 'Patient Experience (HCAHPS)'
         AND (
             Measure_ID LIKE '%_SN_P'
             OR Measure_ID LIKE '%_U_P'
             OR Measure_ID LIKE '%_N_P'
             OR Measure_ID LIKE '%_0_6'
             OR Measure_ID LIKE '%_DN'
         )
         THEN 'Lower is Better'
    ELSE 'Higher is Better'
END AS Directionality
FROM DistinctMeasures;
GO


-- Step 5: Verify Integrity & Completeness Before Power BI

-- 1. Confirm UNION ALL preserves every row across all four views
SELECT
    (SELECT COUNT(*) FROM clean.vw_timely_effective_care)
  + (SELECT COUNT(*) FROM clean.vw_unplanned_visits)
  + (SELECT COUNT(*) FROM clean.vw_complications_deaths)
  + (SELECT COUNT(*) FROM clean.vw_hcahps)            AS Sum_Of_Four_Views,
    (SELECT COUNT(*) FROM dw.vw_fact_hospital_performance) AS Unified_Fact_Rows;

-- 2. Audit reporting completeness (%) by domain and hospital type
SELECT
    h.Hospital_Type,
    f.Clinical_Domain,
    COUNT(*) AS Total_Rows,
    SUM(f.Is_Score_Available) AS Available_Scores,
    CAST(100.0 * SUM(f.Is_Score_Available) / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS Completeness_Pct
FROM dw.vw_fact_hospital_performance f
INNER JOIN clean.vw_hospital_general h
    ON f.Facility_ID = h.Facility_ID
GROUP BY h.Hospital_Type, f.Clinical_Domain
ORDER BY h.Hospital_Type, f.Clinical_Domain;



