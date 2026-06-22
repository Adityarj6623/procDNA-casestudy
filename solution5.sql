USE procdna;

WITH AccountDoctorCounts AS (
    SELECT 
        Account_ID,
        COUNT(DISTINCT HCP_ID) AS Affiliated_Doctors
    FROM affiliation
    GROUP BY Account_ID
),
OurDrugSales AS (
    SELECT 
        a.Account_ID,
        COUNT(DISTINCT s.HCP_ID) AS Active_Doctors,
        SUM(s.Prescription_Volume) AS Our_Drug_Volume
    FROM affiliation a
    JOIN sales s ON a.HCP_ID = s.HCP_ID
    WHERE s.Drug_ID = 'DRG001'
    GROUP BY a.Account_ID
)
SELECT 
    adc.Account_ID,
    adc.Affiliated_Doctors AS `# Affiliated Doctors`,
    COALESCE(ods.Active_Doctors, 0) AS `# Active Doctors`,
    COALESCE(ods.Our_Drug_Volume, 0) AS `Our Drug Prescription Volume`,
    ROUND(
        CASE 
           
            WHEN COALESCE(ods.Active_Doctors, 0) = 0 THEN 0 
            ELSE (ods.Our_Drug_Volume * 1.0) / ods.Active_Doctors 
        END, 2
    ) AS `Prescription Volume per Active Doctor`
FROM AccountDoctorCounts adc
LEFT JOIN OurDrugSales ods ON adc.Account_ID = ods.Account_ID
ORDER BY `Prescription Volume per Active Doctor` ASC
LIMIT 10;

