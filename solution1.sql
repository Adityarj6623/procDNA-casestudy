USE procdna;
SELECT 
    HCP_ID,
    COUNT(Alert_ID) AS `Total Alerts`
FROM alerts
GROUP BY HCP_ID
ORDER BY `Total Alerts` DESC
LIMIT 10;


SELECT 
    HCP_ID,
    SUM(Prescription_Volume) AS `Total Prescription Volume`
FROM sales
WHERE HCP_ID IN (SELECT DISTINCT HCP_ID FROM alerts)
GROUP BY HCP_ID
ORDER BY `Total Prescription Volume` DESC
LIMIT 10;
