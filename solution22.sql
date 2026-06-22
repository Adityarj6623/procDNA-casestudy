USE procdna;

WITH FirstPositiveAlert AS (
    SELECT 
        HCP_ID,
        MIN(Alert_Date) AS First_Alert_Date,
        COUNT(Alert_ID) AS Total_Positive_Alerts
    FROM alerts
    WHERE Lab_Result = 'Positive'
    GROUP BY HCP_ID
),
PrescribedInWindow AS (
    SELECT DISTINCT f.HCP_ID
    FROM FirstPositiveAlert f
    JOIN sales s ON f.HCP_ID = s.HCP_ID
    WHERE s.Prescription_Date BETWEEN f.First_Alert_Date AND DATE_ADD(f.First_Alert_Date, INTERVAL 30 DAY)
)
(
    SELECT 
        'Step 1: At least 1 Positive Alert' AS `Funnel Step`, 
        COUNT(HCP_ID) AS `HCP Count` 
    FROM FirstPositiveAlert
)
UNION ALL
(
    SELECT 
        'Step 2: Multiple Positive Alerts' AS `Funnel Step`, 
        COUNT(HCP_ID) AS `HCP Count`
    FROM FirstPositiveAlert 
    WHERE Total_Positive_Alerts > 1
)
UNION ALL
(
    SELECT 
        'Step 3: Multiple Alerts + NO Rx in 30 Days' AS `Funnel Step`, 
        COUNT(f.HCP_ID) AS `HCP Count`
    FROM FirstPositiveAlert f
    LEFT JOIN PrescribedInWindow p ON f.HCP_ID = p.HCP_ID
    WHERE f.Total_Positive_Alerts > 1 
      AND p.HCP_ID IS NULL
);


