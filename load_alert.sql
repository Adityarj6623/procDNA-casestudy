-- Enable local infile loading on the server
SET GLOBAL local_infile = 1;

USE procdna;

-- 1. Create the table structure
CREATE TABLE IF NOT EXISTS alerts (
    Alert_ID VARCHAR(20) PRIMARY KEY,
    Alert_Date DATE,
    HCP_ID VARCHAR(20),
    Lab_Result VARCHAR(20)
);

-- 2. Load the CSV data using LOCAL
LOAD DATA LOCAL INFILE 'C:/Users/Aadi/Desktop/procdna-sol/dataset/Alerts.csv'
INTO TABLE alerts
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' 
IGNORE 1 LINES
(Alert_ID, @temp_date, HCP_ID, Lab_Result)
SET Alert_Date = STR_TO_DATE(@temp_date, '%d-%m-%Y');

-- 3. Verify the data loaded correctly
SELECT * FROM alerts LIMIT 10;