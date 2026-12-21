# AegisLife Risk Analysis Capstone

## Project overview

This project analyzes AegisLife policy and claims data to summarize claim activity, outcomes, regional patterns, and data quality. The workflow uses MySQL for data storage and SQL analysis, Python/Jupyter for validation and analysis, and Power BI for the interactive dashboard.

## Business problem

Insurance decision-makers need a dependable view of claims across products, regions, dates, and outcomes to understand where workload is concentrated, monitor claim decisions, and identify records that deserve operational review. When policy, customer, and claim data are spread across tables—or contain inconsistent statuses, unmatched records, and unusual date patterns—reported KPIs can be difficult to trust. That makes it harder to prioritize follow-up and distinguish a genuine business signal from a data-quality issue.

This capstone addresses that reporting and decision-support problem by combining five AegisLife data tables and analyzing 6,000 customers, 9,500 policies, and 4,800 claims. It uses SQL, Python, and Power BI to define and cross-check claim KPIs, compare claim patterns across product, region, and time, and surface data that may need investigation. The business question is: **How can AegisLife use its policy and claims data to monitor claim activity and outcomes, focus operational review, and make better-informed decisions with transparent, quality-checked reporting?**

The analysis identifies areas for investigation—such as the concentration of claims on October 31, unmatched regional claims, and fraud-flagged records. These are review signals, not proof of their causes or confirmed fraud. The project is descriptive decision support; it does not establish that an intervention will reduce costs or delays, and the dashboard's loss ratio is not a standard period-matched actuarial loss ratio (see limitations below).

## Data

The MySQL database is named `aegislife_risk_analytics` and contains five tables:

- `customer_master`
- `policy_details`
- `claim_history`
- `agent_info`
- `customer_feedback`

Confirmed row counts used in the analysis are 6,000 customers, 9,500 policies, and 4,800 claims.

## Reproducing the analysis

1. Import the project data files into the MySQL database `aegislife_risk_analytics`.
2. Run the project SQL queries from MySQL Workbench.
3. Open `Aegislife_Risk_Analytics.ipynb` in Jupyter, set up the SQL connection, and run the required cells in order.
4. Connect Power BI Desktop to the MySQL database and refresh the imported tables.
5. Compare the SQL, Python, and Power BI outputs when validating a KPI.

The connection pattern used by the notebook is:

```text
mysql+pymysql://<username>:<password>@127.0.0.1:3306/aegislife_risk_analytics
```

Python packages used for the analysis include `pandas`, `numpy`, `scipy`, `matplotlib`, `seaborn`, `sqlalchemy`, and `pymysql`. Install only the packages needed by the notebook environment.

## KPI definitions and interpretation

- **Total claims:** 4,800 claim records.
- **Approval rate:** 3,083 approved claims divided by 3,083 approved plus 1,173 rejected claims, or 72.44%. The 544 pending claims are excluded from the denominator.
- **Fraud claim ratio:** 284 fraud-flagged records divided by 4,800 claims, or 5.92%. A flag indicates a record for review and does not confirm fraud.
- **Claim frequency rate:** 50.34% in the dashboard, calculated from linked claims relative to the 9,500 policies.
- **Policy lapse ratio:** 15.95% as shown in the dashboard. Refer to the Power BI measure for its exact numerator and denominator.
- **Average claim amount:** ₹1.50 million as displayed in the dashboard.
- **Loss ratio:** 1,767.39% as calculated in the dashboard. See the limitations below before interpreting this measure.

## Main findings

1. Health has 1,619 claims and Term has 1,116. Together they account for 2,735 claims, or 57.0% of all claim records.
2. October 2025 has 797 claims. Of these, 746 (93.6%) are dated October 31. The user confirmed the 746-record count in the source spreadsheet. The cause of the concentration is unknown.
3. South, North, and West have 971, 954, and 951 claims, respectively. Together they account for 2,876 claims, or 59.9% of all records. Eighteen claims are unmatched in the regional view.
4. The approval rate is 72.44% of decided claims. Pending claims are excluded.
5. There are 284 fraud-flagged records, or 5.92% of claims. Flags are not confirmed fraud.

## Recommendations and scenario assumptions

- Reconcile the 746 October 31 records against event, entry, and import dates. No financial saving is estimated.
- Consider a processing pilot for Health and Term. If a one-day improvement reaches 5% of their 2,735 claims, about 137 claims would finish one day sooner. This is a planning scenario, not a measured outcome.
- Create a first-stage review queue for the 284 fraud-flagged records. If 10% are escalated, about 28–29 cases would receive deeper review. This estimates workload only.

The 5% processing and 10% escalation figures are assumptions for planning. They are not forecasts or proven causal impacts.

## Data quality checks and limitations

- The notebook found 25 policies whose end dates precede their start dates.
- Eighteen claims are unmatched in the regional analysis and cannot be assigned to a region until the links are reconciled.
- The October 31 concentration appears in both the source spreadsheet and imported data, but its cause is not known.
- Nineteen lowercase approval-status values were combined with the standard Approved status during normalization.
- SQL and Python comparisons covered 1,769 groups. Five grouped average amounts differed by ₹0.01 due to rounding.
- The dashboard loss ratio divides cumulative approved claim amounts by annual premiums. The periods are not matched, and the data do not include earned premium for the claim observation period. The tables also lack separate paid-claim and outstanding-reserve fields. Therefore, 1,767.39% should be treated as the dashboard calculation, not as a standard period-matched actuarial loss ratio.

## Project outputs

Include the finalized project files in the submission repository:

- SQL schema and analysis scripts.
- Jupyter notebook or Python analysis scripts.
- Power BI dashboard file.
- Two-page executive report PDF.
- Analytical report presentation deck.
- AI Usage Log in the format requested by the project guideline.

The AI Usage Log sample should be reviewed and completed before submission. Keep it separate from the analytical report unless the project guideline says otherwise.

## Generative AI use

ChatGPT was used for help with importing project files into SQL and Power BI, importing SQL data into Python, suggesting SQL KPIs, creating Power BI measures,creating presentation and organizing the executive report. The AI Usage Log records these uses in the required format.
