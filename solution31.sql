USE procdna;
WITH DoctorPrescriptionVolume AS (
    SELECT
        HCP_ID,
        SUM(Prescription_Volume) AS Total_Prescription_Volume,
        SUM(
            CASE
                WHEN Drug_ID = 'DRG001'
                THEN Prescription_Volume
                ELSE 0
            END
        ) AS Our_Drug_Volume,
        SUM(
            CASE
                WHEN Drug_ID <> 'DRG001'
                THEN Prescription_Volume
                ELSE 0
            END
        ) AS Competitor_Drug_Volume
    FROM sales
    GROUP BY HCP_ID
),
TopDoctors AS (
    SELECT
        *,
        RANK() OVER (
            ORDER BY Total_Prescription_Volume DESC
        ) AS Prescription_Rank
    FROM DoctorPrescriptionVolume
)
SELECT
    Prescription_Rank,
    HCP_ID,
    Total_Prescription_Volume,
    ROUND(
        (Our_Drug_Volume * 100.0) /
        Total_Prescription_Volume,
        2
    ) AS Our_Drug_Share_Percent,

    ROUND(
        (Competitor_Drug_Volume * 100.0) /
        Total_Prescription_Volume,
        2
    ) AS Competitor_Share_Percent

FROM TopDoctors
WHERE Prescription_Rank <= 10
ORDER BY Prescription_Rank;


