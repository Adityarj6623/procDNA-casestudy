USE procdna;

-- Create the table structure
CREATE TABLE IF NOT EXISTS sales (
    Prescription_ID VARCHAR(20) PRIMARY KEY,
    Prescription_Date DATE,
    HCP_ID VARCHAR(20),
    Drug_Name VARCHAR(50),
    Drug_ID VARCHAR(20),
    Prescription_Volume INT
);

-- Load the Sales CSV data and handle the date format conversion
LOAD DATA LOCAL INFILE 'C:/Users/Aadi/Desktop/procdna-sol/dataset/Sales.csv'
INTO TABLE sales
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' 
IGNORE 1 LINES
(Prescription_ID, @temp_date, HCP_ID, Drug_Name, Drug_ID, Prescription_Volume)
SET Prescription_Date = STR_TO_DATE(@temp_date, '%d-%m-%Y');

-- Verify the data
SELECT * FROM sales LIMIT 10;