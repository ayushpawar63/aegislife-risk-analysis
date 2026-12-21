# I created a new schema for aegislife risk analtyics.

# Then i created all table for all 5 sheet.

## I converted each Excel file to CSV, then imported the data into its MySQL table with the required constraints.

## customer_master_stage: blank ages and out-of-range risk scores
## policy_details_stage: policy end dates that precede start dates
## claim_history_stage: blank claim amounts and unmatched Policy_IDs
## customer_feedback_stage: anonymous responses with blank Customer_IDs 

create database	Aegislife_risk_analytics;

use Aegislife_risk_analytics;

CREATE TABLE customer_master (
    Customer_ID VARCHAR(20) NOT null,
    Full_Name VARCHAR(100) NOT null,
    Age INT NULL,
    Gender VARCHAR(20) NOT NULL,
    Marital_Status VARCHAR(20) NOT null,
    Occupation VARCHAR(30) NOT null,
    Region VARCHAR(20) NOT null,
    Smoking_Status VARCHAR(3) NOT NULL,
    Pre_Existing_Illness VARCHAR(3) NOT NULL,
    Risk_Score DECIMAL(5,4) NULL,
    Date_Joined DATE NOT NULL,
    validation_status VARCHAR(10) NOT NULL DEFAULT 'Valid',

    PRIMARY KEY (Customer_ID),

    CONSTRAINT chk_customer_age
        CHECK (Age IS NULL OR Age >= 0),

    CONSTRAINT chk_customer_risk_score
        CHECK (Risk_Score IS NULL OR Risk_Score BETWEEN 0 AND 1),

    CONSTRAINT chk_customer_validation_status
        CHECK (validation_status IN ('Valid', 'Review'))
);

CREATE TABLE agent_info (
    Agent_ID VARCHAR(20) NOT NULL,
    Region VARCHAR(20) NOT NULL,
    Join_Date DATE NOT NULL,
    Total_Policies_Sold INT NOT NULL,
    Lapsed_Policies INT NOT NULL,
    Avg_Premium_Sold DECIMAL(12,2) NOT NULL,
    Fraud_Association INT NOT NULL,
    validation_status VARCHAR(10) NOT NULL DEFAULT 'Valid',

    PRIMARY KEY (Agent_ID),

    CONSTRAINT chk_agent_region
        CHECK (Region IN ('North', 'South', 'East', 'West', 'Central', 'North-East')),

    CONSTRAINT chk_agent_policy_counts
        CHECK (
            Total_Policies_Sold >= 0
            AND Lapsed_Policies >= 0
            AND Lapsed_Policies <= Total_Policies_Sold
        ),

    CONSTRAINT chk_agent_premium
        CHECK (Avg_Premium_Sold >= 0),

    CONSTRAINT chk_agent_fraud_association
        CHECK (Fraud_Association >= 0),

    CONSTRAINT chk_agent_validation_status
        CHECK (validation_status IN ('Valid', 'Review'))
);

CREATE TABLE policy_details (
    Policy_ID VARCHAR(20) NOT NULL,
    Customer_ID VARCHAR(20) NOT NULL,
    Product_Type VARCHAR(20) NOT NULL,
    Coverage_Amount DECIMAL(12,2) NOT NULL,
    Annual_Premium DECIMAL(12,2) NOT NULL,
    Policy_Start_Date DATE NOT NULL,
    Policy_End_Date DATE NOT NULL,
    Agent_ID VARCHAR(20) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    validation_status VARCHAR(10) NOT NULL DEFAULT 'Valid',

    PRIMARY KEY (Policy_ID),

    CONSTRAINT fk_policy_customer
        FOREIGN KEY (Customer_ID) REFERENCES customer_master (Customer_ID),

    CONSTRAINT fk_policy_agent
        FOREIGN KEY (Agent_ID) REFERENCES agent_info (Agent_ID),

    CONSTRAINT chk_policy_product
        CHECK (Product_Type IN ('Term', 'Whole', 'Health', 'Vehicle', 'Property')),

    CONSTRAINT chk_policy_status
        CHECK (Status IN ('Active', 'Lapsed', 'Cancelled')),

    CONSTRAINT chk_policy_amounts
        CHECK (Coverage_Amount >= 0 AND Annual_Premium >= 0),

    CONSTRAINT chk_policy_dates
        CHECK (Policy_End_Date >= Policy_Start_Date),

    CONSTRAINT chk_policy_validation_status
        CHECK (validation_status IN ('Valid', 'Review'))
);

CREATE TABLE claim_history (
    Claim_ID VARCHAR(20) NOT NULL,
    Policy_ID VARCHAR(20) NOT NULL,
    Claim_Date DATE NOT NULL,
    Claim_Amount DECIMAL(12,2) NULL,
    Claim_Status VARCHAR(20) NOT NULL,
    Claim_Type VARCHAR(20) NOT NULL,
    Fraud_Flag VARCHAR(3) NOT NULL,
    Days_To_Process INT NOT NULL,
    validation_status VARCHAR(10) NOT NULL DEFAULT 'Valid',

    PRIMARY KEY (Claim_ID),

    CONSTRAINT fk_claim_policy
        FOREIGN KEY (Policy_ID) REFERENCES policy_details (Policy_ID),

    CONSTRAINT chk_claim_status
        CHECK (Claim_Status IN ('Approved', 'Rejected', 'Pending')),

    CONSTRAINT chk_claim_type
        CHECK (Claim_Type IN ('Hospital', 'Accident', 'Death', 'Theft', 'Other')),

    CONSTRAINT chk_claim_fraud_flag
        CHECK (Fraud_Flag IN ('Yes', 'No')),

    CONSTRAINT chk_claim_amount
        CHECK (Claim_Amount IS NULL OR Claim_Amount >= 0),

    CONSTRAINT chk_claim_days
        CHECK (Days_To_Process >= 0),

    CONSTRAINT chk_claim_validation_status
        CHECK (validation_status IN ('Valid', 'Review'))
);

CREATE TABLE customer_feedback_surveys (
    Feedback_ID VARCHAR(20) NOT NULL,
    Customer_ID VARCHAR(20) NULL,
    Date_Submitted DATE NOT NULL,
    Feedback_Text TEXT NULL,
    Satisfaction_Score INT NOT NULL,
    Contacted_Agent VARCHAR(3) NOT NULL,
    Referred_Claim VARCHAR(3) NOT NULL,
    validation_status VARCHAR(10) NOT NULL DEFAULT 'Valid',

    PRIMARY KEY (Feedback_ID),

    CONSTRAINT fk_feedback_customer
        FOREIGN KEY (Customer_ID) REFERENCES customer_master (Customer_ID),

    CONSTRAINT chk_feedback_score
        CHECK (Satisfaction_Score BETWEEN 1 AND 5),

    CONSTRAINT chk_feedback_contacted
        CHECK (Contacted_Agent IN ('Yes', 'No')),

    CONSTRAINT chk_feedback_referred
        CHECK (Referred_Claim IN ('Yes', 'No')),

    CONSTRAINT chk_feedback_validation_status
        CHECK (validation_status IN ('Valid', 'Review'))
);

SHOW COLUMNS FROM customer_feedback_surveys LIKE 'validation_status';

ALTER TABLE customer_feedback_surveys
MODIFY COLUMN validation_status VARCHAR(10) NULL DEFAULT NULL;


SELECT * FROM customer_master;

select * from agent_info;

SELECT 'customer_master' AS table_name, COUNT(*) AS records
FROM customer_master
UNION ALL
SELECT 'agent_info', COUNT(*) FROM agent_info
UNION ALL
SELECT 'policy_details', COUNT(*) FROM policy_details
UNION ALL
SELECT 'claim_history', COUNT(*) FROM claim_history
UNION ALL
SELECT 'customer_feedback_surveys', COUNT(*) FROM customer_feedback_surveys;

select * from customer_master;
select * from agent_info;
select * from policy_details;
select * from claim_history;
select * from customer_feedback_surveys;

## Join customer, policy, claim, and agent details
## Policies without claims still appear with NULL claim fields.
## Policies with multiple claims can appear on multiple rows.

select c.Customer_ID,
c.Full_Name,
p.Policy_ID,
p.Product_Type,
cl.Claim_ID,
cl.Claim_Date,
cl.Claim_Amount,
a.Agent_ID,
a.Region as Agent_Region
from policy_details as p
left join
customer_master as c on
p.Customer_ID = c.Customer_ID
left join 
claim_history as cl on
cl.Policy_ID = p.Policy_ID
left join
agent_info as a on
a.Agent_ID = p.Agent_ID
order by c.Customer_ID;

## Now its time to define KPI's.

## First KPI---

-- This query shows how many claims were made per policy, grouped by region, product type and agent.

SELECT
    c.Region AS Customer_Region,
    p.Product_Type,
    p.Agent_ID,
    COUNT(DISTINCT p.Policy_ID) AS Policy_Count,
    COUNT(DISTINCT cl.Claim_ID) AS Claim_Count,
    ROUND(
        COUNT(DISTINCT cl.Claim_ID) * 1.0
        / NULLIF(COUNT(DISTINCT p.Policy_ID), 0),
        4
    ) AS Claims_Per_Policy
FROM policy_details AS p
LEFT JOIN customer_master AS c
    ON c.Customer_ID = p.Customer_ID
LEFT JOIN claim_history AS cl
    ON cl.Policy_ID = p.Policy_ID
GROUP BY
    c.Region,
    p.Product_Type,
    p.Agent_ID
ORDER BY
    c.Region,
    p.Product_Type,
    p.Agent_ID;
    
## Second KPI----
    
# -- This query calculates the average recorded claim amount by customer region, agent region, product_type and agent.
 
 SELECT
    c.Region AS Customer_Region,
    a.Region AS Agent_Region,
    p.Product_Type,
    a.Agent_ID,
    round(AVG(cl.Claim_Amount), 2) AS Average_Claim_Amount
FROM claim_history AS cl
LEFT JOIN policy_details AS p
    ON cl.Policy_ID = p.Policy_ID
LEFT JOIN customer_master AS c
    ON p.Customer_ID = c.Customer_ID
LEFT JOIN agent_info AS a
    ON p.Agent_ID = a.Agent_ID
GROUP BY c.Region, a.Region, p.Product_Type, a.Agent_ID;

## Third KPI---

-- Calculate the percentage of decided claims that were approved.

SELECT
    c.Region AS Customer_Region,
    a.Region AS Agent_Region,
    p.Product_Type,
    a.Agent_ID,
    ROUND(
        100.0 * SUM(CASE WHEN cl.Claim_Status = 'Approved' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN cl.Claim_Status IN ('Approved', 'Rejected') THEN 1 ELSE 0 END), 0),
        2
    ) 
 AS Approval_Rate_Percent
FROM claim_history AS cl
left JOIN policy_details AS p
    ON cl.Policy_ID = p.Policy_ID
left JOIN customer_master AS c
    ON p.Customer_ID = c.Customer_ID
left JOIN agent_info AS a
    ON p.Agent_ID = a.Agent_ID
GROUP BY c.Region, a.Region, p.Product_Type, a.Agent_ID;

## Fourth KPI----

# here i calculated loss ratio.
# A loss ratio above 100% means approved claim amounts exceed annual premiums for that group.

SELECT
    c.Region AS Customer_Region,
    a.Region AS Agent_Region,
    p.Product_Type,
    p.Agent_ID,
    CONCAT(
    ROUND(
        100 * SUM(COALESCE(cl.Approved_Claim_Amount, 0))
        / NULLIF(SUM(p.Annual_Premium), 0),
        2
    ),
    '%'
) AS Loss_Ratio
FROM policy_details AS p
LEFT JOIN customer_master AS c
    ON p.Customer_ID = c.Customer_ID
LEFT JOIN agent_info AS a
    ON p.Agent_ID = a.Agent_ID
LEFT JOIN (
    SELECT
        Policy_ID,
        SUM(CASE WHEN LOWER(TRIM(Claim_Status)) = 'approved' THEN Claim_Amount ELSE 0 END)
            AS Approved_Claim_Amount
    FROM claim_history
    GROUP BY Policy_ID
) AS cl
    ON p.Policy_ID = cl.Policy_ID
GROUP BY c.Region, a.Region, p.Product_Type, p.Agent_ID;

## Fifth KPI---

# Show the percentage of claims flagged for fraud in each group.

SELECT
    c.Region AS Customer_Region,
    a.Region AS Agent_Region,
    p.Product_Type,
    p.Agent_ID,
    SUM(CASE WHEN cl.Fraud_Flag = 'Yes' THEN 1 ELSE 0 END) AS Fraud_Claims,
    COUNT(*) AS Total_Claims,
    ROUND(
        100.0 * SUM(CASE WHEN cl.Fraud_Flag = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS Fraud_Ratio_Percent
FROM claim_history AS cl
LEFT JOIN policy_details AS p
    ON cl.Policy_ID = p.Policy_ID
LEFT JOIN customer_master AS c
    ON p.Customer_ID = c.Customer_ID
LEFT JOIN agent_info AS a
    ON p.Agent_ID = a.Agent_ID
GROUP BY c.Region, a.Region, p.Product_Type, p.Agent_ID;

## I have define KPI's on the base of data that i imported from excel sheet file..
