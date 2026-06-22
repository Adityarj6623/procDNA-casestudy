USE procdna;
WITH Top10AlertHCPs AS (
    SELECT HCP_ID
    FROM alerts
    GROUP BY HCP_ID
    ORDER BY COUNT(Alert_ID) DESC
    LIMIT 10
)
SELECT 
    s.Drug_Name AS `Competitor Drug Name`,
    s.Drug_ID,
    SUM(s.Prescription_Volume) AS `Total Prescription Volume`
FROM sales s
JOIN Top10AlertHCPs t ON s.HCP_ID = t.HCP_ID
WHERE s.Drug_ID != 'DRG001' -- Exclude our drug
GROUP BY s.Drug_Name, s.Drug_ID
ORDER BY `Total Prescription Volume` DESC
LIMIT 1;






-- USE procdna;

-- WITH DoctorPrescriptionVolume AS (
--     SELECT
--         HCP_ID,

--         SUM(Prescription_Volume) AS Total_Prescription_Volume,

--         SUM(
--             CASE
--                 WHEN Drug_ID = 'DRG001'
--                 THEN Prescription_Volume
--                 ELSE 0
--             END
--         ) AS Our_Drug_Volume,

--         SUM(
--             CASE
--                 WHEN Drug_ID <> 'DRG001'
--                 THEN Prescription_Volume
--                 ELSE 0
--             END
--         ) AS Competitor_Drug_Volume

--     FROM sales
--     GROUP BY HCP_ID
-- ),

-- TopDoctors AS (
--     SELECT
--         *,
--         RANK() OVER (
--             ORDER BY Total_Prescription_Volume DESC
--         ) AS Prescription_Rank

--     FROM DoctorPrescriptionVolume
-- )

-- SELECT
--     s.Drug_Name AS `Competitor Drug Name`,
--     s.Drug_ID,

--     SUM(s.Prescription_Volume) AS `Total Prescription Volume`

-- FROM sales s

-- JOIN
-- (
--     SELECT *
--     FROM TopDoctors
--     WHERE Prescription_Rank <= 10
-- ) t

-- ON s.HCP_ID = t.HCP_ID

-- WHERE s.Drug_ID <> 'DRG001'

-- GROUP BY
--     s.Drug_Name,
--     s.Drug_ID

-- ORDER BY `Total Prescription Volume` DESC

-- LIMIT 1;