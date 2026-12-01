-- ============================================================================
-- PART A: TABLE CREATION & DATA LOAD
-- Farmers Insurance Analysis (PMFBY)
-- ============================================================================
-- You can only load data from local storage if the local_infile parameter is set to 1
SET GLOBAL local_infile = 1;
-- You might need to change the local_infile parameter by editing it in the configuration file
-- Open "my.ini" (Windows) or "my.cnf" (Mac/Linux) and set local_infile=1

CREATE SCHEMA IF NOT EXISTS ndap;
USE ndap;

DROP TABLE IF EXISTS FarmersInsuranceData;

-- NOTE: column names below are "cleaned" versions of the raw CSV headers
-- (the CSV has stray spaces in some headers, e.g. "Insurance units",
-- "InsuredLandArea ", "PercentageMaleFarmersCovered ", etc.). The column
-- ORDER below matches the CSV column order exactly, so LOAD DATA below maps
-- correctly regardless of the raw header text.
CREATE TABLE IF NOT EXISTS FarmersInsuranceData (
    rowID INT PRIMARY KEY,
    srcYear INT,
    srcStateName VARCHAR(255),
    srcDistrictName VARCHAR(255),
    InsuranceUnits INT,
    TotalFarmersCovered INT,
    ApplicationsLoaneeFarmers INT,
    ApplicationsNonLoaneeFarmers INT,
    InsuredLandArea FLOAT,
    FarmersPremiumAmount FLOAT,
    StatePremiumAmount FLOAT,
    GOVPremiumAmount FLOAT,
    GrossPremiumAmountToBePaid FLOAT,
    SumInsured FLOAT,
    PercentageMaleFarmersCovered FLOAT,
    PercentageFemaleFarmersCovered FLOAT,
    PercentageOthersCovered FLOAT,
    PercentageSCFarmersCovered FLOAT,
    PercentageSTFarmersCovered FLOAT,
    PercentageOBCFarmersCovered FLOAT,
    PercentageGeneralFarmersCovered FLOAT,
    PercentageMarginalFarmers FLOAT,
    PercentageSmallFarmers FLOAT,
    PercentageOtherFarmers FLOAT,
    YearCode INT,
    Year_ VARCHAR(255),          -- renamed from "Year" (reserved-word-adjacent) to avoid ambiguity
    Country VARCHAR(255),
    StateCode INT,
    DistrictCode INT,
    TotalPopulation INT,
    TotalPopulationUrban INT,
    TotalPopulationRural INT,
    TotalPopulationMale INT,
    TotalPopulationMaleUrban INT,
    TotalPopulationMaleRural INT,
    TotalPopulationFemale INT,
    TotalPopulationFemaleUrban INT,
    TotalPopulationFemaleRural INT,
    NumberOfHouseholds INT,
    NumberOfHouseholdsUrban INT,
    NumberOfHouseholdsRural INT,
    LandAreaUrban FLOAT,
    LandAreaRural FLOAT,
    LandArea FLOAT
);

-- Update the file path below to wherever data.csv lives on YOUR machine.
-- On Windows, use double backslashes or forward slashes, e.g. 'C:/Users/you/Downloads/data.csv'
LOAD DATA LOCAL INFILE 'data.csv'
INTO TABLE FarmersInsuranceData
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(rowID, srcYear, srcStateName, srcDistrictName, InsuranceUnits, TotalFarmersCovered,
 ApplicationsLoaneeFarmers, ApplicationsNonLoaneeFarmers, InsuredLandArea,
 FarmersPremiumAmount, StatePremiumAmount, GOVPremiumAmount, GrossPremiumAmountToBePaid,
 SumInsured, @PercentageMaleFarmersCovered, @PercentageFemaleFarmersCovered,
 PercentageOthersCovered, PercentageSCFarmersCovered, @PercentageSTFarmersCovered,
 PercentageOBCFarmersCovered, @PercentageGeneralFarmersCovered, PercentageMarginalFarmers,
 PercentageSmallFarmers, PercentageOtherFarmers, YearCode, Year_, Country, StateCode,
 DistrictCode, TotalPopulation, TotalPopulationUrban, TotalPopulationRural,
 TotalPopulationMale, TotalPopulationMaleUrban, TotalPopulationMaleRural,
 TotalPopulationFemale, TotalPopulationFemaleUrban, TotalPopulationFemaleRural,
 NumberOfHouseholds, NumberOfHouseholdsUrban, NumberOfHouseholdsRural,
 LandAreaUrban, LandAreaRural, LandArea)
SET
    -- several % columns are blank for many rows in the raw CSV; NULLIF/blank
    -- handling keeps those as NULL instead of erroring or silently becoming 0
    PercentageMaleFarmersCovered   = NULLIF(@PercentageMaleFarmersCovered, ''),
    PercentageFemaleFarmersCovered = NULLIF(@PercentageFemaleFarmersCovered, ''),
    PercentageSTFarmersCovered     = NULLIF(@PercentageSTFarmersCovered, ''),
    PercentageGeneralFarmersCovered = NULLIF(@PercentageGeneralFarmersCovered, '');

-- Sanity check
SELECT COUNT(*) AS row_count FROM FarmersInsuranceData;
SELECT * FROM FarmersInsuranceData LIMIT 5;


-- ============================================================================
-- PART B: ASSIGNMENT QUERIES (Q1-Q26)
-- ============================================================================
USE ndap;

-- ----------------------------------------------------------------------------------------------
-- SECTION 1.
-- SELECT Queries [5 Marks]

-- Q1. Retrieve the names of all states (srcStateName) from the dataset. [2 Marks]
SELECT DISTINCT srcStateName
FROM FarmersInsuranceData;

-- ###

-- Q2. Retrieve the total number of farmers covered (TotalFarmersCovered) and the sum insured
--     (SumInsured) for each state (srcStateName), ordered by TotalFarmersCovered descending. [3 Marks]
SELECT
    srcStateName,
    SUM(TotalFarmersCovered) AS TotalFarmersCovered,
    SUM(SumInsured)          AS TotalSumInsured
FROM FarmersInsuranceData
GROUP BY srcStateName
ORDER BY TotalFarmersCovered DESC;

-- ###

-- --------------------------------------------------------------------------------------
-- SECTION 2.
-- Filtering Data (WHERE) [15 Marks]

-- Q3. Retrieve all records where Year is '2020'. [2 Marks]
SELECT *
FROM FarmersInsuranceData
WHERE srcYear = 2020;

-- ###

-- Q4. Retrieve all rows where TotalPopulationRural > 1 million and srcStateName = 'HIMACHAL PRADESH'. [3 Marks]
SELECT *
FROM FarmersInsuranceData
WHERE TotalPopulationRural > 1000000
  AND srcStateName = 'HIMACHAL PRADESH';

-- ###

-- Q5. Retrieve srcStateName, srcDistrictName, and the sum of FarmersPremiumAmount for each
--     district in 2018, ordered by FarmersPremiumAmount ascending. [5 Marks]
SELECT
    srcStateName,
    srcDistrictName,
    SUM(FarmersPremiumAmount) AS TotalFarmersPremiumAmount
FROM FarmersInsuranceData
WHERE srcYear = 2018
GROUP BY srcStateName, srcDistrictName
ORDER BY TotalFarmersPremiumAmount ASC;

-- ###

-- Q6. Retrieve TotalFarmersCovered and GrossPremiumAmountToBePaid for each state where
--     InsuredLandArea > 5.0 and Year is 2018. [5 Marks]
SELECT
    srcStateName,
    SUM(TotalFarmersCovered)        AS TotalFarmersCovered,
    SUM(GrossPremiumAmountToBePaid) AS TotalGrossPremiumAmount
FROM FarmersInsuranceData
WHERE InsuredLandArea > 5.0
  AND srcYear = 2018
GROUP BY srcStateName;

-- ###
-- ------------------------------------------------------------------------------------------------

-- SECTION 3.
-- Aggregation (GROUP BY) [10 marks]

-- Q7. Calculate the average insured land area (InsuredLandArea) for each year (srcYear). [3 Marks]
SELECT
    srcYear,
    AVG(InsuredLandArea) AS AvgInsuredLandArea
FROM FarmersInsuranceData
GROUP BY srcYear
ORDER BY srcYear;

-- ###

-- Q8. Calculate TotalFarmersCovered for each district where InsuranceUnits > 0. [3 Marks]
SELECT
    srcDistrictName,
    SUM(TotalFarmersCovered) AS TotalFarmersCovered
FROM FarmersInsuranceData
WHERE InsuranceUnits > 0
GROUP BY srcDistrictName;

-- ###

-- Q9. For each state, calculate total premium amounts (FarmersPremiumAmount, StatePremiumAmount,
--     GOVPremiumAmount) and TotalFarmersCovered. Only include records where SumInsured > 500,000
--     (remember to check for scaling). [4 Marks]
--
-- NOTE ON SCALING: SumInsured in this dataset is stored in LAKHS (max value ~275,018),
-- so a raw filter of "SumInsured > 500000" would return zero rows. We convert to rupees
-- (multiply by 100,000) before comparing against the 500,000-rupee threshold.
SELECT
    srcStateName,
    SUM(FarmersPremiumAmount) AS TotalFarmersPremiumAmount,
    SUM(StatePremiumAmount)   AS TotalStatePremiumAmount,
    SUM(GOVPremiumAmount)     AS TotalGOVPremiumAmount,
    SUM(TotalFarmersCovered)  AS TotalFarmersCovered
FROM FarmersInsuranceData
WHERE SumInsured * 100000 > 500000   -- SumInsured (Lakhs) converted to rupees
GROUP BY srcStateName;

-- ###
-- -------------------------------------------------------------------------------------------------
-- SECTION 4.
-- Sorting Data (ORDER BY) [10 Marks]

-- Q10. Retrieve the top 5 districts with the highest TotalPopulation in 2020. [2 Marks]
SELECT
    srcStateName,
    srcDistrictName,
    TotalPopulation
FROM FarmersInsuranceData
WHERE srcYear = 2020
ORDER BY TotalPopulation DESC
LIMIT 5;

-- ###

-- Q11. Retrieve srcStateName, srcDistrictName, and SumInsured for the 10 districts with the
--      lowest non-zero FarmersPremiumAmount, ordered by SumInsured then FarmersPremiumAmount. [3 Marks]
SELECT *
FROM (
    SELECT
        srcStateName,
        srcDistrictName,
        SumInsured,
        FarmersPremiumAmount
    FROM FarmersInsuranceData
    WHERE FarmersPremiumAmount > 0
    ORDER BY FarmersPremiumAmount ASC
    LIMIT 10
) AS lowest_premium_districts
ORDER BY SumInsured ASC, FarmersPremiumAmount ASC;

-- ###

-- Q12. Retrieve the top 3 states along with the year where the ratio of insured farmers
--      (TotalFarmersCovered) to total population (TotalPopulation) is highest, sorted by
--      the ratio descending. [5 Marks]
SELECT
    srcStateName,
    srcYear,
    SUM(TotalFarmersCovered) / SUM(TotalPopulation) AS CoverageRatio
FROM FarmersInsuranceData
WHERE TotalPopulation > 0
GROUP BY srcStateName, srcYear
ORDER BY CoverageRatio DESC
LIMIT 3;

-- ###
-- -------------------------------------------------------------------------------------------------

-- SECTION 5.
-- String Functions [6 Marks]

-- Q13. Create StateShortName by retrieving the first 3 characters of srcStateName
--      for each unique state. [2 Marks]
SELECT DISTINCT
    srcStateName,
    LEFT(srcStateName, 3) AS StateShortName
FROM FarmersInsuranceData;

-- ###

-- Q14. Retrieve srcDistrictName where the district name starts with 'B'. [2 Marks]
SELECT DISTINCT srcDistrictName
FROM FarmersInsuranceData
WHERE srcDistrictName LIKE 'B%';

-- ###

-- Q15. Retrieve srcStateName and srcDistrictName where the district name contains
--      'pur' at the end. [2 Marks]
SELECT DISTINCT srcStateName, srcDistrictName
FROM FarmersInsuranceData
WHERE srcDistrictName LIKE '%pur';

-- ###
-- -------------------------------------------------------------------------------------------------

-- SECTION 6.
-- Joins [14 Marks]

-- Q16. Perform an INNER JOIN between srcStateName and srcDistrictName to retrieve the
--      aggregated FarmersPremiumAmount for districts where the district's InsuranceUnits
--      for an individual year is greater than 10. [4 Marks]
--
-- The 'districts'/'states' reference tables don't exist yet at this point (they're created
-- in Q22), so this self-joins the table on (state, district) to practice INNER JOIN syntax:
-- t1 supplies the premium figures being aggregated, t2 supplies the per-year InsuranceUnits filter.
SELECT
    t1.srcStateName,
    t1.srcDistrictName,
    SUM(t1.FarmersPremiumAmount) AS TotalFarmersPremiumAmount
FROM FarmersInsuranceData t1
INNER JOIN FarmersInsuranceData t2
    ON t1.srcStateName    = t2.srcStateName
   AND t1.srcDistrictName = t2.srcDistrictName
WHERE t2.InsuranceUnits > 10
GROUP BY t1.srcStateName, t1.srcDistrictName;

-- ###

-- Q17. Retrieve srcStateName, srcDistrictName, Year, TotalPopulation for each district and the
--      highest recorded FarmersPremiumAmount for that district over all available years.
--      Return only districts where the highest FarmersPremiumAmount exceeds 20 crores. [5 Marks]
--
-- FarmersPremiumAmount is in LAKHS -> 20 crores = 2000 Lakhs.
WITH RankedPremiums AS (
    SELECT
        srcStateName,
        srcDistrictName,
        srcYear,
        TotalPopulation,
        FarmersPremiumAmount,
        RANK() OVER (
            PARTITION BY srcStateName, srcDistrictName
            ORDER BY FarmersPremiumAmount DESC
        ) AS rnk
    FROM FarmersInsuranceData
)
SELECT
    srcStateName,
    srcDistrictName,
    srcYear AS Year,
    TotalPopulation,
    FarmersPremiumAmount AS MaxFarmersPremiumAmount
FROM RankedPremiums
WHERE rnk = 1
  AND FarmersPremiumAmount > 2000;   -- 2000 Lakhs = 20 crores

-- ###

-- Q18. Perform a LEFT JOIN to combine total population statistics with farmers' data
--      (TotalFarmersCovered, SumInsured) per district/state. Return total FarmersPremiumAmount
--      and average population per district (aggregated over years), where total
--      FarmersPremiumAmount > 100 crores. Sort by total farmers' premium, highest first. [5 Marks]
--
-- FarmersPremiumAmount is in LAKHS -> 100 crores = 10000 Lakhs.
-- Again self-joined (on state + district + year) since 'districts'/'states' don't exist yet.
SELECT
    f.srcStateName,
    f.srcDistrictName,
    SUM(f.FarmersPremiumAmount) AS TotalFarmersPremiumAmount,
    AVG(p.TotalPopulation)      AS AvgTotalPopulation
FROM FarmersInsuranceData f
LEFT JOIN FarmersInsuranceData p
    ON f.srcStateName    = p.srcStateName
   AND f.srcDistrictName = p.srcDistrictName
   AND f.srcYear         = p.srcYear
GROUP BY f.srcStateName, f.srcDistrictName
HAVING SUM(f.FarmersPremiumAmount) > 10000   -- 10000 Lakhs = 100 crores
ORDER BY TotalFarmersPremiumAmount DESC;

-- ###
-- -------------------------------------------------------------------------------------------------

-- SECTION 7.
-- Subqueries [10 Marks]

-- Q19. Find districts (srcDistrictName) where TotalFarmersCovered is greater than the
--      average TotalFarmersCovered across all records. [2 Marks]
SELECT
    srcDistrictName,
    TotalFarmersCovered
FROM FarmersInsuranceData
WHERE TotalFarmersCovered > (
    SELECT AVG(TotalFarmersCovered) FROM FarmersInsuranceData
);

-- ###

-- Q20. Find srcStateName where SumInsured is higher than the SumInsured of the district
--      with the highest FarmersPremiumAmount. [3 Marks]
SELECT DISTINCT srcStateName
FROM FarmersInsuranceData
WHERE SumInsured > (
    SELECT SumInsured
    FROM FarmersInsuranceData
    ORDER BY FarmersPremiumAmount DESC
    LIMIT 1
);

-- ###

-- Q21. Find srcDistrictName where FarmersPremiumAmount is higher than the average
--      FarmersPremiumAmount of the state with the highest TotalPopulation. [5 Marks]
--
-- "State with the highest population" = the (state, year) combo with the highest total
-- population summed across its districts, to avoid double-counting across years.
SELECT
    srcDistrictName,
    FarmersPremiumAmount
FROM FarmersInsuranceData
WHERE FarmersPremiumAmount > (
    SELECT AVG(FarmersPremiumAmount)
    FROM FarmersInsuranceData
    WHERE srcStateName = (
        SELECT srcStateName
        FROM (
            SELECT srcStateName, srcYear, SUM(TotalPopulation) AS StateYearPopulation
            FROM FarmersInsuranceData
            GROUP BY srcStateName, srcYear
        ) AS state_year_population
        ORDER BY StateYearPopulation DESC
        LIMIT 1
    )
);

-- ###
-- -------------------------------------------------------------------------------------------------

-- SECTION 8.
-- Data Integrity (Constraints, Foreign Keys) [4 Marks]

-- Q22. Create a 'districts' table (DistrictCode PK, DistrictName, StateCode) and a
--      'states' table (StateCode PK, StateName). [2 Marks]
CREATE TABLE IF NOT EXISTS states (
    StateCode INT PRIMARY KEY,
    StateName VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS districts (
    DistrictCode INT PRIMARY KEY,
    DistrictName VARCHAR(255),
    StateCode INT
);

-- ###

-- Q23. Add a foreign key constraint to 'districts' referencing StateCode in 'states'. [2 Marks]
ALTER TABLE districts
ADD CONSTRAINT fk_districts_state
FOREIGN KEY (StateCode) REFERENCES states(StateCode);

-- ###
-- -------------------------------------------------------------------------------------------------

-- SECTION 9.
-- UPDATE and DELETE [6 Marks]

-- Q24. Update FarmersPremiumAmount to 500.0 where rowID = 1. [2 Marks]
UPDATE FarmersInsuranceData
SET FarmersPremiumAmount = 500.0
WHERE rowID = 1;

-- ###

-- Q25. Update Year to '2021' for all records where srcStateName is 'HIMACHAL PRADESH'. [2 Marks]
UPDATE FarmersInsuranceData
SET srcYear = 2021
WHERE srcStateName = 'HIMACHAL PRADESH';

-- ###

-- Q26. Delete all records where TotalFarmersCovered < 10000 and Year is 2020. [2 Marks]
DELETE FROM FarmersInsuranceData
WHERE TotalFarmersCovered < 10000
  AND srcYear = 2020;

-- ###
