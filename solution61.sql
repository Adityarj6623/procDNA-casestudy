USE procdna;

WITH FirstPosAlert AS (
    SELECT 
        HCP_ID, 
        MIN(Alert_Date) AS First_Alert_Date
    FROM alerts
    WHERE Lab_Result = 'Positive'
    GROUP BY HCP_ID
),
PrePostSales AS (
    SELECT 
        f.HCP_ID,
        COALESCE(SUM(CASE 
            WHEN s.Prescription_Date >= DATE_SUB(f.First_Alert_Date, INTERVAL 90 DAY) 
             AND s.Prescription_Date < f.First_Alert_Date 
            THEN s.Prescription_Volume ELSE 0 END), 0) AS Pre_Volume,
        COALESCE(SUM(CASE 
            WHEN s.Prescription_Date >= f.First_Alert_Date 
             AND s.Prescription_Date <= DATE_ADD(f.First_Alert_Date, INTERVAL 90 DAY) 
            THEN s.Prescription_Volume ELSE 0 END), 0) AS Post_Volume
    FROM FirstPosAlert f
    LEFT JOIN sales s ON f.HCP_ID = s.HCP_ID AND s.Drug_ID = 'DRG001'
    GROUP BY f.HCP_ID
)
SELECT 
    HCP_ID,
    Pre_Volume AS `Total Prescription Volume Before Alert`,
    Post_Volume AS `Total Prescription Volume After Alert`,
    ROUND(((Post_Volume - Pre_Volume) * 100.0) / Pre_Volume, 2) AS `Lift %`
FROM PrePostSales
WHERE Pre_Volume > 0 
ORDER BY `Lift %` DESC
LIMIT 10;

