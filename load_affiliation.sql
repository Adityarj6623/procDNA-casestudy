USE procdna;

-- Create the table structure
CREATE TABLE IF NOT EXISTS affiliation (
    HCP_ID VARCHAR(20),
    Account_ID VARCHAR(20),
    Account_Name VARCHAR(100),
    PRIMARY KEY (HCP_ID, Account_ID) -- Composite primary key assuming an HCP can belong to multiple accounts
);

-- Load the Affiliation CSV data
LOAD DATA LOCAL INFILE 'C:/Users/Aadi/Desktop/procdna-sol/dataset/Affiliation.csv'
INTO TABLE affiliation
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' 
IGNORE 1 LINES
(HCP_ID, Account_ID, Account_Name);

-- Verify the data
SELECT * FROM affiliation LIMIT 10;