# Specialty Pharma Commercial Analytics — Marketing Mix Modeling, SFE & HCP Targeting

An end-to-end **Commercial Analytics & Data Science Portfolio Project** analyzing **120 weeks of specialty pharmaceutical sales** across 20 territories (5 regions) and **3,000 target physicians (HCPs)**, built using **R (Econometric MMM & Binomial GLM)**, **Python (ML, Causal Inference & Forecasting)**, **T-SQL (Star Schema)**, **Excel (Live Formulas & Charts)**, and **Tableau Calculated Fields**.

---

## Repository Structure

```text
Pharma-Commercial-Analytics-MMM/
├── Dataset/
│   └── Pharma_Commercial_SFE_and_MMM.xlsx          # 4-sheet modeled workbook (Exec Summary, Channel ROI, 2.4K Weeks, 3K HCPs)
├── Reports/
│   ├── Pharma_Commercial_Executive_Dashboard.pdf   # 2-page Tableau-style Executive SFE & MMM Dashboard
│   └── Pharma_Commercial_Strategy_and_MMM_Report.pdf # 2-page Consulting Strategy, Econometric MMM & HCP Targeting Report
├── Scripts/
│   ├── Pharma_Commercial_Star_Schema.sql           # T-SQL Star Schema DDL, Regional Quota Attainment, A/B & Window Queries
│   ├── Pharma_MMM_and_Econometrics.R               # R script: Geometric Adstock, Log-Log MMM OLS, Causal OLS & Binomial GLM
│   └── Pharma_Advanced_Analytics_ML.ipynb          # Pre-executed Python Notebook (MMM, NBA A/B Test, Propensity ML, Forecast)
└── README.md
```

---

## Executive KPIs (120-Week Brand Performance)

| Metric | Value | Scope / Benchmark |
| :--- | :--- | :--- |
| **Total Net Sales** | **$482.38M** | 120 weeks across 20 territories (5 regions) |
| **Total Prescription Volume** | **1,468,688 TRx** | Includes 477,638 New-to-Brand (NRx) prescriptions |
| **Quota Attainment** | **146.65%** | All 5 regions above plan (Mid-Atlantic leads at 150.29%) |
| **Promotional Spend & ROI** | **$48.74M (9.90x)** | Field Rep Detailing, Digital Omnichannel & Speaker Programs |
| **HCP New-Indication Adoption** | **67.97%** | 3,000 target physicians across IQVIA Deciles 1–10 |

---

## Data Modeling: 4-Table Star Schema (T-SQL)

`Scripts/Pharma_Commercial_Star_Schema.sql` implements a normalized Star Schema for enterprise BI & reporting:
- **Fact Tables:** `Fact_Territory_Weekly_Sales` (2,400 territory-weeks, TRx/NRx, channel spend, payer Tier-1 formulary %, competitor SOV) and `Fact_HCP_Engagement` (3,000 HCPs, 12M call/digital/speaker activity, adoption outcome).
- **Dimension Tables:** `Dim_Territory` (`Territory_Key`, `Territory_ID`, `Region`) and `Dim_HCP` (`HCP_Key`, `HCP_ID`, `Specialty`, `IQVIA_Decile`, `Segment_Tier`, `Formulary_Access_Score`).

---

## Statistical & Machine Learning Modules

### 1. Econometric Marketing Mix Modeling (R & Python)
- **Specification:** Log-Log OLS with geometric adstock carryover (`decay = 0.45` Rep, `0.30` Digital, `0.55` Speaker) controlling for Tier-1 payer formulary coverage and competitor share-of-voice.
- **Marginal ROI ($ Incremental Sales per $1 Spent):**
  - **Digital Omnichannel:** **$11.31 / $1** (Elasticity: `0.2112`)
  - **Field Rep Detailing:** **$3.34 / $1** (Elasticity: `0.2311`)
  - **Speaker Programs:** **$0.53 / $1** (Elasticity: `0.0070`)

### 2. Next-Best-Action (NBA) Omnichannel A/B Test
- **Control (Standard Cadence):** `615.0` mean weekly TRx
- **Treatment (NBA Omnichannel):** `701.8` mean weekly TRx
- **Measured Lift:** **+14.11% TRx lift** (Welch's *t* = `20.32`, *p* < `0.0001`)

### 3. Causal Inference — Speaker Program Impact (OLS)
- Controlling for `IQVIA_Decile`, `Rep_Calls_12M`, `Digital_Engagements_12M`, and `Formulary_Access_Score`, peer speaker attendance causes a **+3.73% lift in 12-month TRx growth** (SE = `0.27%`).

### 4. HCP Propensity-to-Adopt Model (Binomial Logistic Regression)
- **Holdout Performance (80/20 Split):** **0.815 ROC-AUC** | **75.50% Accuracy**
- **Standardized Log-Odds Drivers:** `IQVIA_Decile` (`+0.917`), `Speaker_Attended` (`+0.505`), `Rep_Calls_12M` (`+0.304`), `Digital_Engagements_12M` (`+0.265`), `Formulary_Access_Score` (`+0.253`).

### 5. Predictive Weekly Sales Forecasting (Fourier Seasonal + Trend OLS)
- **12-Week Holdout Validation:** **1.06% MAPE** | **$0.06M RMSE**
- **Next 12-Week Forecast:** **$56.37M** total projected net sales.

---

## Tableau Calculated Fields (Ready for Tableau Desktop)

Connect `Dataset/Pharma_Commercial_SFE_and_MMM.xlsx` in Tableau and create these calculated fields:

```text
// Quota Attainment %
SUM([Net_Sales_USD]) / SUM([Quota_USD])

// Blended Promotional ROI
SUM([Net_Sales_USD]) / (SUM([Rep_Spend_USD]) + SUM([Digital_Spend_USD]) + SUM([Speaker_Spend_USD]))

// New-Indication Adoption Rate %
AVG([Adopted_New_Indication])

// NRx Share of TRx %
SUM([NRx_Volume]) / SUM([TRx_Volume])
```

---

## How to Run Locally

```bash
git clone https://github.com/VishwajeetSingh33/Pharma-Commercial-Analytics-MMM.git
cd Pharma-Commercial-Analytics-MMM
pip install numpy pandas matplotlib seaborn openpyxl jupyter
jupyter notebook Scripts/Pharma_Advanced_Analytics_ML.ipynb
# Or run the R econometric pipeline:
Rscript Scripts/Pharma_MMM_and_Econometrics.R
```

---

**Author:** Vishwajeet Singh | [LinkedIn](https://www.linkedin.com/in/vishburnziee) | [GitHub](https://github.com/VishwajeetSingh33) | `Vishwajeetcr34@gmail.com`
