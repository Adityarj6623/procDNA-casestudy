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
),
HCP_Segments AS (
    SELECT 
        HCP_ID,
        CASE 
            WHEN Pre_Volume = 0 THEN NULL
            ELSE ((Post_Volume - Pre_Volume) * 100.0) / Pre_Volume 
        END AS Lift_Pct,
        CASE 
            WHEN Pre_Volume = 0 AND Post_Volume > 0 THEN 'New starters'
            WHEN Pre_Volume > 0 AND (((Post_Volume - Pre_Volume) * 100.0) / Pre_Volume) >= 20.0 THEN 'Growers'
            ELSE 'Non-responders' 
        END AS Segment
    FROM PrePostSales
)
(
    SELECT 
        Segment,
        COUNT(HCP_ID) AS HCPs,
        ROUND(AVG(Lift_Pct), 2) AS `Avg Lift`
    FROM HCP_Segments
    GROUP BY Segment
)
UNION ALL
(
    SELECT 
        'Total' AS Segment,
        COUNT(HCP_ID) AS HCPs,
        ROUND(AVG(Lift_Pct), 2) AS `Avg Lift`
    FROM HCP_Segments
);