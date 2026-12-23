/* ============================================================================
   TELCO CUSTOMER CHURN — DATA AUDIT, CLEANING & EXECUTIVE ANALYTICS (T-SQL)
   Database: TelecomChurnDB
   Source:   dbo.stg_telco_churn (7,043 records)
   Output:   dbo.clean_telco_churn
   ============================================================================ */

-- ============================================================================
-- 1. DATABASE SETUP (Optional: uncomment only for a fresh rebuild)
-- ============================================================================
/*
USE master;
GO

ALTER DATABASE TelecomChurnDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE IF EXISTS TelecomChurnDB;
GO

CREATE DATABASE TelecomChurnDB;
GO
*/

USE TelecomChurnDB;
GO


-- ============================================================================
-- 2. DATA PROFILING & QUALITY AUDIT (dbo.stg_telco_churn)
-- ============================================================================

-- 2.1 Check total row count
SELECT COUNT(*) AS Total_Rows
FROM dbo.stg_telco_churn;

-- 2.2 Inspect table schema
SELECT 
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_telco_churn'
ORDER BY ORDINAL_POSITION;

-- 2.3 Universal NULL, blank, and whitespace audit across all columns
SELECT
    COUNT(*)                                             AS Total_Rows,
    COUNT(*) - COUNT(NULLIF(TRIM(customerID), ''))       AS Missing_CustomerID,
    COUNT(*) - COUNT(NULLIF(TRIM(gender), ''))           AS Missing_Gender,
    COUNT(*) - COUNT(NULLIF(TRIM(SeniorCitizen), ''))    AS Missing_SeniorCitizen,
    COUNT(*) - COUNT(NULLIF(TRIM(Partner), ''))          AS Missing_Partner,
    COUNT(*) - COUNT(NULLIF(TRIM(Dependents), ''))       AS Missing_Dependents,
    COUNT(*) - COUNT(NULLIF(TRIM(tenure), ''))           AS Missing_Tenure,
    COUNT(*) - COUNT(NULLIF(TRIM(PhoneService), ''))     AS Missing_PhoneService,
    COUNT(*) - COUNT(NULLIF(TRIM(MultipleLines), ''))    AS Missing_MultipleLines,
    COUNT(*) - COUNT(NULLIF(TRIM(InternetService), ''))  AS Missing_InternetService,
    COUNT(*) - COUNT(NULLIF(TRIM(OnlineSecurity), ''))   AS Missing_OnlineSecurity,
    COUNT(*) - COUNT(NULLIF(TRIM(OnlineBackup), ''))     AS Missing_OnlineBackup,
    COUNT(*) - COUNT(NULLIF(TRIM(DeviceProtection), '')) AS Missing_DeviceProtection,
    COUNT(*) - COUNT(NULLIF(TRIM(TechSupport), ''))      AS Missing_TechSupport,
    COUNT(*) - COUNT(NULLIF(TRIM(StreamingTV), ''))      AS Missing_StreamingTV,
    COUNT(*) - COUNT(NULLIF(TRIM(StreamingMovies), ''))  AS Missing_StreamingMovies,
    COUNT(*) - COUNT(NULLIF(TRIM(Contract), ''))         AS Missing_Contract,
    COUNT(*) - COUNT(NULLIF(TRIM(PaperlessBilling), '')) AS Missing_PaperlessBilling,
    COUNT(*) - COUNT(NULLIF(TRIM(PaymentMethod), ''))    AS Missing_PaymentMethod,
    COUNT(*) - COUNT(MonthlyCharges)                     AS Missing_MonthlyCharges,
    COUNT(*) - COUNT(TotalCharges)                       AS Missing_TotalCharges,
    COUNT(*) - COUNT(NULLIF(TRIM(Churn), ''))            AS Missing_Churn
FROM dbo.stg_telco_churn;

-- 2.4 Inspect the 11 NULL records in TotalCharges
SELECT customerID, tenure, MonthlyCharges, TotalCharges, Contract, Churn
FROM dbo.stg_telco_churn
WHERE TotalCharges IS NULL;

-- 2.5 Check for duplicate customerIDs
SELECT customerID, COUNT(*) AS Dup_Count
FROM dbo.stg_telco_churn
GROUP BY customerID
HAVING COUNT(*) > 1;

-- 2.6 Audit distinct categorical values (check for typos or inconsistent casing)
SELECT DISTINCT gender           FROM dbo.stg_telco_churn;
SELECT DISTINCT Partner          FROM dbo.stg_telco_churn;
SELECT DISTINCT Dependents       FROM dbo.stg_telco_churn;
SELECT DISTINCT PhoneService     FROM dbo.stg_telco_churn;
SELECT DISTINCT MultipleLines    FROM dbo.stg_telco_churn;
SELECT DISTINCT InternetService  FROM dbo.stg_telco_churn;
SELECT DISTINCT OnlineSecurity   FROM dbo.stg_telco_churn;
SELECT DISTINCT OnlineBackup     FROM dbo.stg_telco_churn;
SELECT DISTINCT DeviceProtection FROM dbo.stg_telco_churn;
SELECT DISTINCT TechSupport      FROM dbo.stg_telco_churn;
SELECT DISTINCT StreamingTV      FROM dbo.stg_telco_churn;
SELECT DISTINCT StreamingMovies  FROM dbo.stg_telco_churn;
SELECT DISTINCT Contract         FROM dbo.stg_telco_churn;
SELECT DISTINCT PaperlessBilling FROM dbo.stg_telco_churn;
SELECT DISTINCT PaymentMethod    FROM dbo.stg_telco_churn;
SELECT DISTINCT Churn            FROM dbo.stg_telco_churn;


-- ============================================================================
-- 3. DATA CLEANING & FEATURE ENGINEERING (dbo.clean_telco_churn)
-- ============================================================================

DROP TABLE IF EXISTS dbo.clean_telco_churn;
GO

SELECT
    -- 1. Identifiers & Demographics
    TRIM(customerID)          AS customerID,
    TRIM(gender)              AS gender,
    CASE 
        WHEN TRY_CAST(TRIM(SeniorCitizen) AS INT) = 1 THEN 'Yes' 
        ELSE 'No' 
    END                       AS SeniorCitizen,
    TRIM(Partner)             AS Partner,
    TRIM(Dependents)          AS Dependents,
    CAST(TRIM(tenure) AS INT) AS tenure,

    -- 2. Services (Parent-child values preserved)
    TRIM(PhoneService)        AS PhoneService,
    TRIM(MultipleLines)       AS MultipleLines,
    TRIM(InternetService)     AS InternetService,
    TRIM(OnlineSecurity)      AS OnlineSecurity,
    TRIM(OnlineBackup)        AS OnlineBackup,
    TRIM(DeviceProtection)    AS DeviceProtection,
    TRIM(TechSupport)         AS TechSupport,
    TRIM(StreamingTV)         AS StreamingTV,
    TRIM(StreamingMovies)     AS StreamingMovies,

    -- 3. Contract & Billing
    TRIM(Contract)                                     AS Contract,
    TRIM(PaperlessBilling)                             AS PaperlessBilling,
    TRIM(PaymentMethod)                                AS PaymentMethod,
    CAST(MonthlyCharges AS DECIMAL(10, 2))             AS MonthlyCharges,
    CAST(COALESCE(TotalCharges, 0.00) AS DECIMAL(10,2)) AS TotalCharges,
    TRIM(Churn)                                        AS Churn,

    -- 4. Feature-Engineered Business Columns
    CASE
        WHEN CAST(TRIM(tenure) AS INT) <= 6  THEN '0-6 Months'
        WHEN CAST(TRIM(tenure) AS INT) <= 12 THEN '7-12 Months'
        WHEN CAST(TRIM(tenure) AS INT) <= 24 THEN '13-24 Months'
        ELSE '24+ Months'
    END AS Tenure_Group,

    CASE
        WHEN MonthlyCharges < 35  THEN 'Low (<$35)'
        WHEN MonthlyCharges <= 70 THEN 'Medium ($35-$70)'
        ELSE 'High (>$70)'
    END AS ARPU_Tier,

    (CASE WHEN TRIM(OnlineSecurity)   = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN TRIM(OnlineBackup)     = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN TRIM(DeviceProtection) = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN TRIM(TechSupport)      = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN TRIM(StreamingTV)      = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN TRIM(StreamingMovies)  = 'Yes' THEN 1 ELSE 0 END) AS Service_Count,

    CASE WHEN TRIM(Churn) = 'Yes' THEN 1 ELSE 0 END AS Is_Churned,

    CAST(
        CASE WHEN TRIM(Churn) = 'Yes' THEN MonthlyCharges ELSE 0.00 END 
        AS DECIMAL(10, 2)
    ) AS MRR_Lost

INTO dbo.clean_telco_churn
FROM dbo.stg_telco_churn;
GO


-- ============================================================================
-- 4. POST-CLEANING VALIDATION & HEADLINE KPIs
-- ============================================================================

-- Verify 7,043 rows, 0 NULLs in TotalCharges, and headline churn metrics
-- Expected: 1,869 churned | 26.54% churn rate | $139,130.85 MRR lost
SELECT 
    COUNT(*)                                       AS Total_Customers,
    COUNT(*) - COUNT(TotalCharges)                 AS Null_TotalCharges,
    SUM(Is_Churned)                                AS Total_Churned,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                  AS Total_MRR_Lost
FROM dbo.clean_telco_churn;


-- ============================================================================
-- 5. BUSINESS ANALYSIS QUERIES
-- ============================================================================

-- Q1: Customer Count Churn % (26.54%) vs. Revenue-Weighted Churn % (30.50%)
SELECT 
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2))           AS Customer_Count_Churn_Pct,
    CAST(SUM(MRR_Lost)   * 100.0 / SUM(MonthlyCharges) AS DECIMAL(5, 2)) AS Revenue_Weighted_Churn_Pct
FROM dbo.clean_telco_churn;

-- Q2: Monthly revenue bleed by ARPU Tier & Contract type
SELECT 
    ARPU_Tier,
    Contract,
    COUNT(*)                                                  AS Total_Customers,
    SUM(Is_Churned)                                           AS Churned_Customers,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                             AS MRR_Lost
FROM dbo.clean_telco_churn
GROUP BY ARPU_Tier, Contract
ORDER BY MRR_Lost DESC;

-- Q3: Churn rate by customer lifecycle stage (Tenure_Group)
SELECT 
    Tenure_Group,
    COUNT(*)                                                  AS Total_Customers,
    SUM(Is_Churned)                                           AS Churned_Customers,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                             AS MRR_Lost
FROM dbo.clean_telco_churn
GROUP BY Tenure_Group
ORDER BY 
    CASE Tenure_Group
        WHEN '0-6 Months'   THEN 1
        WHEN '7-12 Months'  THEN 2
        WHEN '13-24 Months' THEN 3
        WHEN '24+ Months'   THEN 4
    END;

-- Q4: Highest-risk customer cohorts (Contract × ARPU_Tier × Tenure_Group, n >= 30)
SELECT 
    Contract,
    ARPU_Tier,
    Tenure_Group,
    COUNT(*)                                                  AS Total_Customers,
    SUM(Is_Churned)                                           AS Churned_Customers,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                             AS MRR_Lost
FROM dbo.clean_telco_churn
GROUP BY Contract, ARPU_Tier, Tenure_Group
HAVING COUNT(*) >= 30
ORDER BY Churn_Rate_Pct DESC;

-- Q5a: Impact of Tech Support on churn (excluding customers without internet)
SELECT 
    TechSupport,
    COUNT(*)                                                  AS Total_Customers,
    SUM(Is_Churned)                                           AS Churned_Customers,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                             AS MRR_Lost
FROM dbo.clean_telco_churn
WHERE TechSupport <> 'No internet service'
GROUP BY TechSupport
ORDER BY Churn_Rate_Pct DESC;

-- Q5b: Impact of Online Security on churn (excluding customers without internet)
SELECT 
    OnlineSecurity,
    COUNT(*)                                                  AS Total_Customers,
    SUM(Is_Churned)                                           AS Churned_Customers,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                             AS MRR_Lost
FROM dbo.clean_telco_churn
WHERE OnlineSecurity <> 'No internet service'
GROUP BY OnlineSecurity
ORDER BY Churn_Rate_Pct DESC;

-- Q6: Churn rate by payment method (billing friction analysis)
SELECT 
    PaymentMethod,
    COUNT(*)                                                  AS Total_Customers,
    SUM(Is_Churned)                                           AS Churned_Customers,
    CAST(SUM(Is_Churned) * 100.0 / COUNT(*) AS DECIMAL(5, 2)) AS Churn_Rate_Pct,
    SUM(MRR_Lost)                                             AS MRR_Lost
FROM dbo.clean_telco_churn
GROUP BY PaymentMethod
ORDER BY Churn_Rate_Pct DESC;


-- ============================================================================
-- 6. ACTIONABLE RETENTION CALL LIST (Active High-Risk Customers)
-- ============================================================================

SELECT 
    customerID,
    Contract,
    ARPU_Tier,
    Tenure_Group,
    MonthlyCharges,
    PaymentMethod,
    TechSupport,
    OnlineSecurity
FROM dbo.clean_telco_churn
WHERE Is_Churned = 0
  AND Contract = 'Month-to-month'
  AND ARPU_Tier = 'High (>$70)'
  AND Tenure_Group = '0-6 Months'
ORDER BY MonthlyCharges DESC;
