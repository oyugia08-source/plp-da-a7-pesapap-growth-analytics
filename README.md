%%writefile README.md

# PesaPap Growth Analytics

## Project Overview

This project analyses the growth performance of PesaPap, a Kenyan
digital-payments startup.

The analysis evaluates customer acquisition, transaction performance,
customer segmentation, cohort retention and an A/B onboarding experiment.

The objective is to provide actionable insights that support
data-driven growth decisions.

## Database Structure

### 1. Users Table

Contains customer registration information.

- user_id: Primary Key
- signup_date
- county
- acquisition_channel

### 2. Transactions Table

Contains customer transaction records.

- txn_id: Primary Key
- user_id: Foreign Key referencing users.user_id
- txn_date
- product
- amount

### 3. Experiment Table

Contains onboarding experiment information.

- user_id: Primary Key and Foreign Key referencing users.user_id
- group_name
- converted

## Files

- generate_data.py: Generates the datasets.
- users.csv: Customer registration records.
- transactions.csv: Transaction records.
- experiment.csv: Experiment records.
- pesapap_analysis.ipynb: Complete analytical notebook.
- sql/queries.sql: SQL business queries.
- reports/growth_memo.md: Executive growth recommendation.

## How to Run

1. Install the required libraries:

   pip install -r requirements.txt

2. Generate the datasets:

   python generate_data.py

3. Open pesapap_analysis.ipynb in Google Colab or Jupyter Notebook.

4. Run all cells from top to bottom.

## Data Validation

The analysis identifies transactions occurring before the
corresponding customer signup date.

Such transactions are flagged and excluded from behavioural
growth calculations, while the original records are preserved.

## Analytical Methods

- SQL analysis
- KPI scorecard
- RFM segmentation
- Cohort retention analysis
- A/B testing
- Chi-square statistical testing
- Confidence interval estimation

## Headline Recommendation

The onboarding recommendation is based on the observed conversion
difference, statistical significance and 95% confidence interval
reported in the experiment analysis.

See reports/growth_memo.md for the detailed recommendation.
