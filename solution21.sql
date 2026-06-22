USE procdna;
SELECT 
    f.HCP_ID,
    f.Total_Positive_Alerts AS `Positive Alerts`
FROM
(
   
    SELECT 
        HCP_ID,
        MIN(Alert_Date) AS First_Alert_Date,
        COUNT(Alert_ID) AS Total_Positive_Alerts
    FROM alerts
    WHERE Lab_Result = 'Positive'
    GROUP BY HCP_ID
)f
LEFT JOIN
(
    
    SELECT DISTINCT a.HCP_ID
    FROM
    (
        SELECT 
            HCP_ID,
            MIN(Alert_Date) AS First_Alert_Date
        FROM alerts
        WHERE Lab_Result = 'Positive'
        GROUP BY HCP_ID
    ) a
    JOIN sales s 
        ON a.HCP_ID = s.HCP_ID
    WHERE s.Prescription_Date 
          BETWEEN a.First_Alert_Date 
          AND DATE_ADD(a.First_Alert_Date, INTERVAL 30 DAY)
) p
ON f.HCP_ID = p.HCP_ID

WHERE p.HCP_ID IS NULL

ORDER BY f.Total_Positive_Alerts DESC
LIMIT 10;


