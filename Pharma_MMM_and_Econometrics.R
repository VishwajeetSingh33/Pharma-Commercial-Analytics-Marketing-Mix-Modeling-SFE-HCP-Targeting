# ==============================================================================
# Specialty Pharma Commercial Analytics — Econometric MMM & HCP Propensity (R)
# Author: Vishwajeet Singh
# Description:
#   1. Geometric Adstock Transformation & Log-Log Marketing Mix Model (OLS)
#   2. Channel Elasticity & Marginal ROI ($ Incremental Sales per $1 Spent)
#   3. Causal OLS: Speaker Program Impact on HCP TRx Growth
#   4. Logistic Regression (GLM Binomial): HCP New-Indication Adoption Propensity
# ==============================================================================

# Load exported CSV/Excel tables (using readxl or CSV export)
# To run in RStudio / Rscript: install.packages(c("readxl", "dplyr"))
library(readxl)
library(dplyr)

xlsx_path <- "../Dataset/Pharma_Commercial_SFE_and_MMM.xlsx"
df_mmm <- read_excel(xlsx_path, sheet = "Weekly_MMM_Data")
df_hcp <- read_excel(xlsx_path, sheet = "HCP_Targeting_Panel")

# ------------------------------------------------------------------------------
# 1. GEOMETRIC ADSTOCK TRANSFORMATION FUNCTION
# ------------------------------------------------------------------------------
apply_adstock <- function(x, decay = 0.40) {
  out <- numeric(length(x))
  out[1] <- x[1]
  for (i in 2:length(x)) {
    out[i] <- x[i] + decay * out[i - 1]
  }
  return(out)
}

df_mmm <- df_mmm %>%
  arrange(Territory_ID, Week_Start) %>%
  group_by(Territory_ID) %>%
  mutate(
    Adstock_Rep     = apply_adstock(Rep_Spend_USD, decay = 0.45),
    Adstock_Digital = apply_adstock(Digital_Spend_USD, decay = 0.30),
    Adstock_Speaker = apply_adstock(Speaker_Spend_USD, decay = 0.55)
  ) %>%
  ungroup()

# ------------------------------------------------------------------------------
# 2. ECONOMETRIC MARKETING MIX MODEL (LOG-LOG OLS)
# ------------------------------------------------------------------------------
mmm_fit <- lm(
  log(Net_Sales_USD) ~ log1p(Rep_Spend_USD) + log1p(Digital_Spend_USD) +
    log1p(Speaker_Spend_USD) + I(Payer_Formulary_Tier1_Pct / 100) +
    I(Competitor_SOV_Pct / 100),
  data = df_mmm
)
cat("\n=== ECONOMETRIC MARKETING MIX MODEL (OLS) ===\n")
print(summary(mmm_fit))

total_sales <- sum(df_mmm$Net_Sales_USD)
elast <- coef(mmm_fit)[c("log1p(Rep_Spend_USD)", "log1p(Digital_Spend_USD)", "log1p(Speaker_Spend_USD)")]
spend <- c(sum(df_mmm$Rep_Spend_USD), sum(df_mmm$Digital_Spend_USD), sum(df_mmm$Speaker_Spend_USD))
mroi  <- elast * (total_sales / spend)
cat("\nMarginal ROI ($ Incremental Sales per $1 Spent):\n")
print(round(mroi, 2))

# ------------------------------------------------------------------------------
# 3. CAUSAL OLS: SPEAKER PROGRAM IMPACT ON HCP TRx GROWTH
# ------------------------------------------------------------------------------
causal_fit <- lm(
  TRx_Growth_Pct ~ Speaker_Attended + IQVIA_Decile + Rep_Calls_12M +
    Digital_Engagements_12M + Formulary_Access_Score,
  data = df_hcp
)
cat("\n=== CAUSAL SPEAKER PROGRAM IMPACT (OLS) ===\n")
print(round(coef(summary(causal_fit)), 3))

# ------------------------------------------------------------------------------
# 4. HCP PROPENSITY-TO-ADOPT MODEL (LOGISTIC REGRESSION / GLM)
# ------------------------------------------------------------------------------
set.seed(2026)
train_idx <- sample(seq_len(nrow(df_hcp)), size = floor(0.8 * nrow(df_hcp)))
train_df  <- df_hcp[train_idx, ]
test_df   <- df_hcp[-train_idx, ]

logit_fit <- glm(
  Adopted_New_Indication ~ scale(IQVIA_Decile) + scale(Rep_Calls_12M) +
    scale(Digital_Engagements_12M) + scale(Speaker_Attended) +
    scale(Formulary_Access_Score),
  data = train_df,
  family = binomial(link = "logit")
)
cat("\n=== HCP PROPENSITY LOGISTIC REGRESSION ===\n")
print(round(coef(summary(logit_fit)), 3))

pred_prob <- predict(logit_fit, newdata = test_df, type = "response")
acc <- mean((pred_prob >= 0.5) == test_df$Adopted_New_Indication) * 100
cat(sprintf("\nHoldout Classification Accuracy: %.2f%%\n", acc))
