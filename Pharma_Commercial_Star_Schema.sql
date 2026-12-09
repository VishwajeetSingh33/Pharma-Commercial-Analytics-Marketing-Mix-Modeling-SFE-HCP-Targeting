/* ============================================================================
   Specialty Pharma Commercial Analytics — Star Schema & SFE Queries (T-SQL)
   Author: Vishwajeet Singh
   Currency: USD ($ Millions / $K)
   Description:
     1. Star Schema Data Modeling (Dim_Territory, Dim_HCP, Dim_Channel,
        Fact_Territory_Weekly_Sales, Fact_HCP_Engagement)
     2. Regional Net Sales, TRx/NRx Volume & Quota Attainment
     3. Omnichannel Promotional Spend & Unit ROI
     4. HCP Decile Targeting & New-Indication Adoption Funnel
     5. Next-Best-Action (NBA) Omnichannel A/B Experiment Evaluation
     6. Rolling 4-Week Moving Average & WoW Growth (Window Functions)
   ============================================================================ */

-- ============================================================================
-- 1. STAR SCHEMA DDL (SQL Server / T-SQL)
-- ============================================================================
IF OBJECT_ID('dbo.Fact_Territory_Weekly_Sales', 'U') IS NOT NULL DROP TABLE dbo.Fact_Territory_Weekly_Sales;
IF OBJECT_ID('dbo.Fact_HCP_Engagement', 'U') IS NOT NULL DROP TABLE dbo.Fact_HCP_Engagement;
IF OBJECT_ID('dbo.Dim_Territory', 'U') IS NOT NULL DROP TABLE dbo.Dim_Territory;
IF OBJECT_ID('dbo.Dim_HCP', 'U') IS NOT NULL DROP TABLE dbo.Dim_HCP;
GO

CREATE TABLE dbo.Dim_Territory (
    Territory_Key INT IDENTITY(1,1) PRIMARY KEY,
    Territory_ID  VARCHAR(20) NOT NULL UNIQUE,
    Region        VARCHAR(30) NOT NULL
);

CREATE TABLE dbo.Dim_HCP (
    HCP_Key                INT IDENTITY(1,1) PRIMARY KEY,
    HCP_ID                 VARCHAR(15) NOT NULL UNIQUE,
    Specialty              VARCHAR(40) NOT NULL,
    Region                 VARCHAR(30) NOT NULL,
    IQVIA_Decile           INT         NOT NULL CHECK (IQVIA_Decile BETWEEN 1 AND 10),
    Segment_Tier           VARCHAR(30) NOT NULL,
    Formulary_Access_Score DECIMAL(5,2) NOT NULL
);

CREATE TABLE dbo.Fact_Territory_Weekly_Sales (
    Sales_Fact_Key            BIGINT IDENTITY(1,1) PRIMARY KEY,
    Week_Start                DATE          NOT NULL,
    Territory_Key             INT           NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Territory(Territory_Key),
    TRx_Volume                INT           NOT NULL,
    NRx_Volume                INT           NOT NULL,
    Net_Sales_USD             DECIMAL(14,2) NOT NULL,
    Quota_USD                 DECIMAL(14,2) NOT NULL,
    Rep_Calls                 INT           NOT NULL,
    E_Detail_Touches          INT           NOT NULL,
    Speaker_Programs          INT           NOT NULL,
    Digital_Impressions_K     DECIMAL(10,1) NOT NULL,
    Samples_Dropped           INT           NOT NULL,
    Rep_Spend_USD             DECIMAL(12,2) NOT NULL,
    Digital_Spend_USD         DECIMAL(12,2) NOT NULL,
    Speaker_Spend_USD         DECIMAL(12,2) NOT NULL,
    Payer_Formulary_Tier1_Pct DECIMAL(5,2)  NOT NULL,
    Competitor_SOV_Pct        DECIMAL(5,2)  NOT NULL,
    Promo_Campaign_AB_Group   VARCHAR(40)   NOT NULL
);

CREATE TABLE dbo.Fact_HCP_Engagement (
    HCP_Key                 INT PRIMARY KEY FOREIGN KEY REFERENCES dbo.Dim_HCP(HCP_Key),
    Baseline_TRx_Monthly    DECIMAL(8,1) NOT NULL,
    Rep_Calls_12M           INT          NOT NULL,
    Digital_Engagements_12M INT          NOT NULL,
    Speaker_Attended        BIT          NOT NULL,
    Adopted_New_Indication  BIT          NOT NULL,
    Current_TRx_Monthly     DECIMAL(8,1) NOT NULL,
    TRx_Growth_Pct          DECIMAL(6,2) NOT NULL
);
GO

-- ============================================================================
-- 2. REGIONAL SALES, TRx/NRx & QUOTA ATTAINMENT
-- ============================================================================
SELECT
    t.Region,
    COUNT(DISTINCT t.Territory_ID)                      AS Territories,
    SUM(f.TRx_Volume)                                   AS Total_TRx,
    SUM(f.NRx_Volume)                                   AS Total_NRx,
    ROUND(SUM(f.Net_Sales_USD) / 1000000.0, 2)          AS Net_Sales_USD_M,
    ROUND(SUM(f.Quota_USD) / 1000000.0, 2)              AS Quota_USD_M,
    ROUND(100.0 * SUM(f.Net_Sales_USD) / NULLIF(SUM(f.Quota_USD), 0), 2) AS Quota_Attainment_Pct,
    DENSE_RANK() OVER (ORDER BY SUM(f.Net_Sales_USD) DESC) AS Sales_Rank
FROM dbo.Fact_Territory_Weekly_Sales f
INNER JOIN dbo.Dim_Territory t ON f.Territory_Key = t.Territory_Key
GROUP BY t.Region
ORDER BY Sales_Rank;

-- ============================================================================
-- 3. OMNICHANNEL PROMOTIONAL SPEND & BLENDED ROI
-- ============================================================================
SELECT
    ROUND(SUM(Net_Sales_USD) / 1000000.0, 2)                             AS Total_Net_Sales_M,
    ROUND(SUM(Rep_Spend_USD) / 1000000.0, 2)                             AS Rep_Spend_M,
    ROUND(SUM(Digital_Spend_USD) / 1000000.0, 2)                         AS Digital_Spend_M,
    ROUND(SUM(Speaker_Spend_USD) / 1000000.0, 2)                         AS Speaker_Spend_M,
    ROUND((SUM(Rep_Spend_USD) + SUM(Digital_Spend_USD) + SUM(Speaker_Spend_USD)) / 1000000.0, 2) AS Total_Promo_Spend_M,
    ROUND(SUM(Net_Sales_USD) / NULLIF(SUM(Rep_Spend_USD + Digital_Spend_USD + Speaker_Spend_USD), 0), 2) AS Blended_Promo_ROI_X
FROM dbo.Fact_Territory_Weekly_Sales;

-- ============================================================================
-- 4. HCP DECILE TARGETING & ADOPTION FUNNEL
-- ============================================================================
SELECT
    h.Segment_Tier,
    COUNT(*)                                                AS HCP_Count,
    ROUND(AVG(e.Baseline_TRx_Monthly), 1)                   AS Avg_Baseline_TRx,
    ROUND(AVG(e.Current_TRx_Monthly), 1)                    AS Avg_Current_TRx,
    ROUND(100.0 * AVG(CAST(e.Adopted_New_Indication AS FLOAT)), 2) AS Adoption_Rate_Pct,
    ROUND(AVG(e.TRx_Growth_Pct), 2)                         AS Avg_TRx_Growth_Pct,
    ROUND(AVG(CAST(e.Rep_Calls_12M AS FLOAT)), 1)           AS Avg_Rep_Calls_12M
FROM dbo.Dim_HCP h
INNER JOIN dbo.Fact_HCP_Engagement e ON h.HCP_Key = e.HCP_Key
GROUP BY h.Segment_Tier
ORDER BY Adoption_Rate_Pct DESC;

-- ============================================================================
-- 5. A/B TEST: NEXT-BEST-ACTION (NBA) OMNICHANNEL VS. STANDARD CADENCE
-- ============================================================================
SELECT
    Promo_Campaign_AB_Group,
    COUNT(*)                                AS Territory_Weeks,
    ROUND(AVG(CAST(TRx_Volume AS FLOAT)), 1) AS Avg_Weekly_TRx,
    ROUND(STDEV(CAST(TRx_Volume AS FLOAT)), 2) AS StdDev_Weekly_TRx,
    ROUND(AVG(Net_Sales_USD), 0)            AS Avg_Weekly_Net_Sales_USD
FROM dbo.Fact_Territory_Weekly_Sales
WHERE Week_Start >= '2025-12-22'
GROUP BY Promo_Campaign_AB_Group;

-- ============================================================================
-- 6. ROLLING 4-WEEK SALES & WoW GROWTH (WINDOW FUNCTIONS)
-- ============================================================================
WITH Weekly_Totals AS (
    SELECT
        Week_Start,
        SUM(TRx_Volume)                         AS Weekly_TRx,
        ROUND(SUM(Net_Sales_USD) / 1000000.0, 2) AS Weekly_Sales_M
    FROM dbo.Fact_Territory_Weekly_Sales
    GROUP BY Week_Start
)
SELECT
    Week_Start,
    Weekly_TRx,
    Weekly_Sales_M,
    ROUND(AVG(Weekly_Sales_M) OVER (ORDER BY Week_Start ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 2) AS Rolling_4W_Avg_Sales_M,
    ROUND(100.0 * (Weekly_Sales_M - LAG(Weekly_Sales_M) OVER (ORDER BY Week_Start)) / NULLIF(LAG(Weekly_Sales_M) OVER (ORDER BY Week_Start), 0), 2) AS WoW_Growth_Pct
FROM Weekly_Totals
ORDER BY Week_Start;
