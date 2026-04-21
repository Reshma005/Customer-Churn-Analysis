select * from churns limit 10;


-- Total Number of customers
SELECT
COUNT(DISTINCT customerid) AS customer_count
FROM
churns


-- check for duplicates in customer ID
SELECT customerid,
COUNT( customerid )as count
FROM churns
GROUP BY customerid
HAVING count(customerid) > 1;


-- How much revenue did maven lose to churned customers?
SELECT 
    Churn,
    COUNT(customerID) AS customer_count,
    ROUND(
        SUM(MonthlyCharges::numeric) * 100.0 
        / SUM(SUM(MonthlyCharges::numeric)) OVER(), 
        1
    ) AS Revenue_Percentage
FROM churns
GROUP BY Churn;

-- Typical tenure for new customers?
SELECT 
    Churn,
    CASE 
        WHEN tenure::int <= 1 THEN '1 Month'
        WHEN tenure::int <= 6 THEN '1-6 Months'
        WHEN tenure::int <= 12 THEN '1 Year'
        WHEN tenure::int <= 24 THEN '1-2 Years'
        ELSE '> 2 Years'
    END AS Tenure_Group,
    COUNT(customerID) AS tenure_count
FROM churns
GROUP BY 
    Churn,
    CASE 
        WHEN tenure::int <= 1 THEN '1 Month'
        WHEN tenure::int <= 6 THEN '1-6 Months'
        WHEN tenure::int <= 12 THEN '1 Year'
        WHEN tenure::int <= 24 THEN '1-2 Years'
        ELSE '> 2 Years'
    END
ORDER BY tenure_count DESC;


-- How much revenue has maven lost?
SELECT 
    Churn AS Customer_Status,
    CEILING(SUM(MonthlyCharges::numeric)) AS Revenue,
    ROUND(
        SUM(MonthlyCharges::numeric) * 100.0 
        / SUM(SUM(MonthlyCharges::numeric)) OVER(), 
        1
    ) AS Revenue_Percentage
FROM churns
GROUP BY Churn;

-- Which cities have the higest churn rates?
SELECT
    InternetService,
    COUNT(customerID) AS Total_Customers,
    CEILING(
        COUNT(CASE WHEN Churn = 'Yes' THEN 1 END) * 100.0 
        / COUNT(customerID)
    ) AS Churn_Rate
FROM churns
GROUP BY InternetService
HAVING COUNT(customerID) > 30
ORDER BY Churn_Rate DESC
LIMIT 4;


-- why did churners leave and how much did it cost?
SELECT 
    Contract AS Churn_Category,
    ROUND(SUM(MonthlyCharges::numeric), 0) AS Churned_Rev,
    CEILING(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER()
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY Contract
ORDER BY Churn_Percentage DESC;


-- What service did churned customers use?
SELECT 
    InternetService,
    COUNT(customerID) AS Churned,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY InternetService
ORDER BY Churned DESC;

-- What contract were churners on?
SELECT 
    Contract,
    COUNT(customerID) AS Churned,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY Contract
ORDER BY Churned DESC;

-- Did churners have premium tech support?
SELECT 
    TechSupport AS Premium_Tech_Support,
    COUNT(customerID) AS Churned,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY TechSupport
ORDER BY Churned DESC;


-- What Internet service were churners on?
SELECT
    InternetService,
    COUNT(customerID) AS Churned,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY InternetService
ORDER BY Churned DESC;


-- Typical tenure for churners
SELECT
    CASE 
        WHEN tenure::int <= 6 THEN '6 months'
        WHEN tenure::int <= 12 THEN '1 Year'
        WHEN tenure::int <= 24 THEN '2 Years'
        ELSE '> 2 Years'
    END AS Tenure_Group,
    COUNT(customerID) AS Churned,
    CEILING(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER()
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY
    CASE 
        WHEN tenure::int <= 6 THEN '6 months'
        WHEN tenure::int <= 12 THEN '1 Year'
        WHEN tenure::int <= 24 THEN '2 Years'
        ELSE '> 2 Years'
    END
ORDER BY Churned DESC;



-- Are high value customers at risk?
SELECT 
    CASE 
        WHEN num_conditions >= 3 THEN 'High Risk'
        WHEN num_conditions = 2 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_level,
    COUNT(customerID) AS num_customers,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS cust_percentage
FROM 
(
    SELECT 
        customerID,
        (
            (CASE WHEN Contract = 'Month-to-month' THEN 1 ELSE 0 END) +
            (CASE WHEN TechSupport = 'No' THEN 1 ELSE 0 END) +
            (CASE WHEN InternetService = 'Fiber optic' THEN 1 ELSE 0 END) +
            (CASE WHEN MonthlyCharges::numeric > 70 THEN 1 ELSE 0 END)
        ) AS num_conditions
    FROM churns
    WHERE 
        Churn = 'No'   -- customers who stayed
        AND tenure::int > 9
) AS subquery
GROUP BY 
    CASE 
        WHEN num_conditions >= 3 THEN 'High Risk'
        WHEN num_conditions = 2 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END;



-- why did customer's churn exactly?
SELECT
    PaymentMethod,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS churn_perc
FROM churns
WHERE Churn = 'Yes'
GROUP BY PaymentMethod
ORDER BY churn_perc DESC
LIMIT 10;


-- What offers were churners on?
SELECT  
    Contract,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY Contract
ORDER BY Churn_Percentage DESC;


-- HOW old were churners?
SELECT  
    CASE
        WHEN tenure::int <= 12 THEN '0 - 1 Year'
        WHEN tenure::int <= 24 THEN '1 - 2 Years'
        WHEN tenure::int <= 48 THEN '2 - 4 Years'
        ELSE  '> 4 Years'
    END AS Tenure_Group,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY
    CASE
        WHEN tenure::int <= 12 THEN '0 - 1 Year'
        WHEN tenure::int <= 24 THEN '1 - 2 Years'
        WHEN tenure::int <= 48 THEN '2 - 4 Years'
        ELSE  '> 4 Years'
    END
ORDER BY Churn_Percentage DESC;



-- What gender were churners?
SELECT
    gender,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY gender
ORDER BY Churn_Percentage DESC;



-- Did churners have dependents
SELECT
    CASE
        WHEN Dependents = 'Yes' THEN 'Has Dependents'
        ELSE 'No Dependents'
    END AS Dependents_Group,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY
    CASE
        WHEN Dependents = 'Yes' THEN 'Has Dependents'
        ELSE 'No Dependents'
    END
ORDER BY Churn_Percentage DESC;


-- Were churners married
SELECT
    Partner AS Married,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY Partner
ORDER BY Churn_Percentage DESC;

-- Do churners have phone lines
SELECT
    PhoneService,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY PhoneService;

-- Do churners have internet service
SELECT
    InternetService,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY InternetService;


-- Did they give referrals
SELECT
    PaperlessBilling AS Referrals,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY PaperlessBilling;


-- What Internet Type did 'Competitor' churners have?
SELECT
    InternetService,
    ROUND(
        COUNT(customerID) * 100.0 
        / SUM(COUNT(customerID)) OVER(), 
        1
    ) AS Churn_Percentage
FROM churns
WHERE Churn = 'Yes'
GROUP BY InternetService
ORDER BY Churn_Percentage DESC;