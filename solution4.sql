USE procdna;

WITH Top10Accounts AS (
    SELECT 
        af.Account_ID,
        COUNT(al.Alert_ID) AS Total_Alerts
    FROM affiliation af
    JOIN alerts al ON af.HCP_ID = al.HCP_ID
    GROUP BY af.Account_ID
    ORDER BY Total_Alerts DESC
    LIMIT 10
),
AccountPrescriptions AS (
    SELECT 
        af.Account_ID,
        COUNT(s.Prescription_ID) AS Our_Drug_Rx_Count
    FROM affiliation af
    JOIN sales s ON af.HCP_ID = s.HCP_ID
    WHERE s.Drug_ID = 'DRG001'
    GROUP BY af.Account_ID
)
SELECT 
    t.Account_ID,
    t.Total_Alerts AS `Total Alerts`,
    COALESCE(rx.Our_Drug_Rx_Count, 0) AS `Our Drug Prescription Count`,
    ROUND((COALESCE(rx.Our_Drug_Rx_Count, 0) * 1.0) / t.Total_Alerts, 4) AS `Conversion Ratio`
FROM Top10Accounts t
LEFT JOIN AccountPrescriptions rx ON t.Account_ID = rx.Account_ID
ORDER BY `Conversion Ratio` ASC;
