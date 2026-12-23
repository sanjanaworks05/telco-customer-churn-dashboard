# Telco Customer Churn — Revenue Risk & Retention Dashboard

An end-to-end customer churn analytics project analyzing **7,043 telecom customer records** to quantify monthly recurring revenue (MRR) at risk, isolate high-churn segments, and deliver targeted retention recommendations for executive stakeholders (CEO / CMO).

![Telco Customer Churn Executive Dashboard](dashboard_preview.png)

---

## Executive Summary

Customer churn is eroding **$139,130.85 in Monthly Recurring Revenue (MRR)**—equivalent to over **$1.67M in annualized revenue loss**—with an overall churn rate of **26.54% (1,869 churned customers)**.

Crucially, churn is not evenly distributed. The heaviest revenue bleed is concentrated among **high-ARPU (>$70/month), month-to-month customers** within their **first 6 months of tenure**, particularly those lacking add-on support services (**Tech Support / Online Security**) and paying via **Electronic Check**.

---

## Key Metrics (Reconciled Across SQL & Google Sheets)

| Metric | Value |
| :--- | :--- |
| **Total Customers** | 7,043 |
| **Churned Customers** | 1,869 |
| **Overall Churn Rate** | 26.54% |
| **Total MRR Lost** | $139,130.85 |

---

## Problem Statement

A telecom provider is experiencing sustained subscriber attrition and needs to move beyond surface-level churn counts to answer three core business questions:

1. **Where is the revenue bleeding?** Which contract types and ARPU tiers drive the largest dollar loss?
2. **When and why do customers leave?** How do tenure, service add-ons, and payment friction impact retention?
3. **Who should retention teams target first?** Which segments offer the highest ROI for proactive outreach?

**Detailed Business Questions Answered:**

1. What is our true Revenue-Weighted Churn (MRR Lost) vs. simple customer count churn?
2. Which subscription tiers and contract types are bleeding the most dollars every month?
3. At what exact stage in the customer lifecycle (Tenure) do subscribers drop off most sharply?
4. Which specific customer profiles represent our Highest-Risk Cohort so we can target them with retention offers?
5. Do customers without value-added support services (like Tech Support or Online Security) churn at a significantly higher rate?
6. Is billing friction (e.g., manual/electronic check payments) driving unnecessary churn?

---

## End-to-End Workflow (SQL → Google Sheets)

### 1. Data Cleaning & Feature Engineering (`Data` tab / SQL)
- Validated and cleaned **7,043 customer records** with zero duplicate accounts or mismatched totals.
- Engineered four analytical columns to enable executive-level slicing:
  - **`Is_Churned`** — Binary flag (`1` for churned, `0` for retained) to allow exact percentage calculations via `AVERAGE()`.
  - **`MRR_Lost`** — Monthly charges attributed strictly to churned customers.
  - **`Tenure_Group`** — Segmented into `0-6 Months`, `7-12 Months`, `13-24 Months`, and `24+ Months`.
  - **`ARPU_Tier`** — Categorized by monthly revenue: `Low (<$35)`, `Medium ($35-$70)`, and `High (>$70)`.

### 2. Analytical Modeling & Reconciliation (`Pivot_Calcs` tab)
Built **five reconciled Pivot Tables** and cross-checked every metric against SQL output:
- **Contract × ARPU_Tier:** `SUM` of `MRR_Lost` ($139,130.85 total).
- **Tenure_Group:** `AVERAGE` of `Is_Churned` (Churn Rate %).
- **TechSupport:** `AVERAGE` of `Is_Churned` (filtered to exclude `No internet service`).
- **OnlineSecurity:** `AVERAGE` of `Is_Churned` (filtered to exclude `No internet service`).
- **PaymentMethod:** `AVERAGE` of `Is_Churned` (sorted descending to highlight payment friction).

### 3. Executive Dashboard (`Dashboard` tab)
- Structured a clean, gridline-free executive canvas with a **4-card horizontal KPI banner** highlighting core churn metrics.
- Built **5 focused visuals** (with `Grand Total` clutter removed, clear axis titles, and direct data labels) to communicate revenue loss and churn drivers at a glance.

---

## Key Findings

### 1. Revenue Bleed by Contract & ARPU Tier
- **Month-to-month contracts** account for **$120,847.10** of lost MRR (~86.9% of total revenue loss).
- The single largest leak is **Month-to-month + High ARPU (>$70)**, driving **$96,576.80/month** in churned revenue alone.
- By comparison, **One year** ($14,118.45) and **Two year** ($4,165.30) contracts show dramatically stronger revenue stability.

### 2. Early-Life Tenure Risk
- **0–6 Months:** **52.94%** churn rate (more than 1 in 2 new customers leave within 6 months).
- **7–12 Months:** **35.89%** churn rate.
- **13–24 Months:** **28.71%** churn rate.
- **24+ Months:** **14.04%** churn rate — nearly **4× more stable** than new cohorts.

### 3. Service Stickiness Gap (Support & Security)
- **Tech Support:** Customers *without* Tech Support churn at **41.64%**, versus just **15.17%** for those with it.
- **Online Security:** Customers *without* Online Security churn at **41.77%**, versus **14.61%** for those with it.

### 4. Payment Method Friction
- **Electronic check:** **45.29%** churn rate — the highest of any payment method.
- **Mailed check:** **19.11%** churn rate.
- **Bank transfer (automatic):** **16.71%** churn rate.
- **Credit card (automatic):** **15.24%** churn rate.

---

## Strategic Business Recommendations

1. **Prioritize High-ARPU Month-to-Month Conversion (CMO / Sales):** Launch targeted annual-contract upgrade incentives (e.g., 1–2 months discounted or loyalty perks) exclusively for **>$70/month, month-to-month** customers to protect the **$96.5K/month** high-value segment.
2. **Overhaul First-90-Day Onboarding (Customer Success):** Because churn peaks at **52.94% in months 0–6**, implement automated onboarding check-ins, proactive usage nudges, and milestone offers before month 6.
3. **Bundle Sticky Add-Ons at Point of Sale (Product / Pricing):** Offer **Tech Support** and **Online Security** as a complimentary 3-month trial or low-cost starter bundle for new internet subscribers, targeting the **~27 percentage-point churn drop** observed among enrolled customers.
4. **Drive Auto-Pay Migration (Operations / Billing):** Incentivize **Electronic Check** users (45.29% churn) to switch to **Automatic Credit Card or Bank Transfer** (~15–17% churn) with a one-time $10–$15 bill credit to reduce passive/billing-friction churn.

---

## Repository Structure

```text
├── README.md                  # Project documentation & executive summary
├── dashboard_preview.png      # Screenshot of the finished Google Sheets Dashboard
├── data/                      # Cleaned dataset / SQL outputs
└── sql/                       # Data cleaning & KPI verification queries
