###############
# Creating and Importing table
# The data used is from this website: https://catalog.data.gov/dataset/crime-data-from-2020-to-present
###############

USE home_schema;

CREATE TABLE crime_data (
    Case_Number BIGINT,
    Date_Reported DATE,
    Date_Occurred DATE,
    Time_Occurred TIME,
    Area_ID INT,
    Area_Name VARCHAR(100),
    Reporting_District_Number INT,
    Crime_Classification INT,
    Crime_Code INT,
    Crime_Description VARCHAR(250),
	MO_Codes VARCHAR(250),
	Victim_Age INT,
    Victim_Sex VARCHAR(10),
    Victim_Ethnicity VARCHAR(100),
    Premises_Code INT,
    Premises_Description VARCHAR(250),
    Weapon_Used_Code INT,
    Weapon_Used_Description VARCHAR(250),
    Status_Code VARCHAR(10),
    Status_Description VARCHAR(250),
    Crime_Code_1 INT,
    Crime_Code_2 INT,
    Crime_Code_3 INT,
    Crime_Code_4 INT,
    Location VARCHAR(250),
    Nearest_Cross_Street VARCHAR(250),
    Latitude DECIMAL(9,6),
    Longitude DECIMAL(9,6)
);

SET GLOBAL local_infile = 1;

SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE 'C:\\Users\\ewlem\\Downloads\\Crime_Data_from_2020_to_Present.csv'
INTO TABLE crime_data
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@case_number, @date_rptd, @date_occ, @time_occ, @area_id, @area_name, @rpt_dist_no, 
 @part, @crm_cd, @crm_cd_desc, @mo_codes, @vict_age, @vict_sex, @vict_descent, 
 @premis_cd, @premis_desc, @weapon_cd, @weapon_desc, @status, @status_desc, 
 @crm_cd_1, @crm_cd_2, @crm_cd_3, @crm_cd_4, @location, @cross_street, @lat, @lon)
SET
Case_Number = @case_number,
Date_Reported = STR_TO_DATE(TRIM(@date_rptd), '%m/%d/%Y %h:%i:%s %p'),
Date_Occurred = STR_TO_DATE(TRIM(@date_occ), '%m/%d/%Y %h:%i:%s %p'),
Time_Occurred = LPAD(@time_occ, 4, '0'), -- ensures 845 → 0845
Area_ID = @area_id,
Area_Name = @area_name,
Reporting_District_Number = @rpt_dist_no,
Crime_Classification = @part,
Crime_Code = @crm_cd,
Crime_Description = @crm_cd_desc,
MO_Codes = @mo_codes,
Victim_Age = NULLIF(@vict_age, ''),
Victim_Sex = @vict_sex,
Victim_Ethnicity = @vict_descent,
Premises_Code = @premis_cd,
Premises_Description = @premis_desc,
Weapon_Used_Code = @weapon_cd,
Weapon_Used_Description = @weapon_desc,
Status_Code = @status,
Status_Description = @status_desc,
Crime_Code_1 = @crm_cd_1,
Crime_Code_2 = @crm_cd_2,
Crime_Code_3 = @crm_cd_3,
Crime_Code_4 = @crm_cd_4,
Location = @location,
Nearest_Cross_Street = @cross_street,
Latitude = NULLIF(@lat, ''),
Longitude = NULLIF(@lon, '');

###############
# Viewing the table
###############

SELECT *
FROM `home_schema`.`crime_data`;

SELECT count(*) AS totalrows
FROM `home_schema`.`crime_data`;

###############
# The amount of rows should be 1,004,991 to match with the excel file
# All columns appear to be useful, some columns are blank however
# Many columns appear structurally sound, some columns could use adjustments with names and structure
###############

###############
# Column adjustment: Area_Name
# Adjust N Hollywood to North Hollywood
###############

SELECT DISTINCT Area_Name
FROM `home_schema`.`crime_data`;

SELECT *
FROM `home_schema`.`crime_data`
WHERE Area_Name = "N Hollywood";

UPDATE `home_schema`.`crime_data`
SET Area_Name = "North Hollywood"
WHERE Area_Name = "N Hollywood";

###############
# Column adjustment: Crime_Description
# Column was all caps, update to capitalize only first letter
###############

UPDATE `home_schema`.`crime_data`
SET Crime_Description = CONCAT(
    UPPER(LEFT(Crime_Description, 1)),
    LOWER(SUBSTRING(Crime_Description, 2))
);

###############
# Column adjustment: Victim_Age
# There are 139 negative ages (-1 to -4), set to null values
# The 0 age values were kept at 0 since most don't have a victim or they were property related crimes
###############

SELECT DISTINCT Victim_Age
FROM `home_schema`.`crime_data`;

SELECT *
FROM `home_schema`.`crime_data`
WHERE Victim_Age < 0;

UPDATE `home_schema`.`crime_data`
SET victim_age = NULL
WHERE victim_age < 0;

###############
# Column adjustment: Victim_Sex
# Adjust M, F, X, H to Male, Female, Unknown, Other respectively
# H was changed to Other since they all had ages associated with them, indicating a person was identified
###############

SELECT DISTINCT Victim_Sex
FROM `home_schema`.`crime_data`;

SELECT *
FROM `home_schema`.`crime_data`
WHERE Victim_Sex = "H";

UPDATE `home_schema`.`crime_data`
SET Victim_Sex = CASE
    WHEN Victim_Sex = "M" THEN "Male"
    WHEN Victim_Sex = "F" THEN "Female"
    WHEN Victim_Sex = "H" THEN "Other"
    ELSE Victim_Sex = "Unknown"
END;

UPDATE `home_schema`.`crime_data`
SET Victim_Sex = "Unknown"
WHERE Victim_Sex = "0";

SELECT Victim_Sex, COUNT(*) AS Sex_Count
FROM `home_schema`.`crime_data`
GROUP BY Victim_Sex
ORDER BY Sex_Count DESC;

###############
# Column adjustment: Victim_Ethnicity
# Adjust M, F, X to Male, Female, None
###############

SELECT DISTINCT Victim_Ethnicity
FROM `home_schema`.`crime_data`;

UPDATE `home_schema`.`crime_data`
SET Victim_Ethnicity = CASE
    WHEN Victim_Ethnicity = "A" THEN "Other Asian"
    WHEN Victim_Ethnicity = "B" THEN "Black"
    WHEN Victim_Ethnicity = "C" THEN "Chinese"
    WHEN Victim_Ethnicity = "D" THEN "Cambodian"
    WHEN Victim_Ethnicity = "F" THEN "Filipino"
    WHEN Victim_Ethnicity = "G" THEN "Guamanian"
    WHEN Victim_Ethnicity = "H" THEN "Hispanic"
    WHEN Victim_Ethnicity = "I" THEN "American Indian / Alaska Native"
    WHEN Victim_Ethnicity = "J" THEN "Japanese"
    WHEN Victim_Ethnicity = "K" THEN "Korean"
    WHEN Victim_Ethnicity = "L" THEN "Laotian"
    WHEN Victim_Ethnicity = "O" THEN "Other"
    WHEN Victim_Ethnicity = "P" THEN "Pacific Islander"
    WHEN Victim_Ethnicity = "S" THEN "Samoan"
    WHEN Victim_Ethnicity = "U" THEN "Hawaiian"
    WHEN Victim_Ethnicity = "V" THEN "Vietnamese"
    WHEN Victim_Ethnicity = "W" THEN "White"
    WHEN Victim_Ethnicity = "X" THEN "Unknown"
    WHEN Victim_Ethnicity = "Z" THEN "Asian Indian"
    ELSE Victim_Ethnicity = "Unknown"
END;

UPDATE `home_schema`.`crime_data`
SET Victim_Ethnicity = "Unknown"
WHERE Victim_Ethnicity = "0";

###############
# Column adjustment: Crime_Classification
# Types of crimes in each part
# https://ucr.fbi.gov/crime-in-the-u.s/2019/crime-in-the-u.s.-2019/topic-pages/offense-definitions
###############

SELECT DISTINCT Crime_Classification
FROM `home_schema`.`crime_data`;

ALTER TABLE `home_schema`.`crime_data`
MODIFY COLUMN Crime_Classification VARCHAR(255);

UPDATE `home_schema`.`crime_data`
SET Crime_Classification = CASE
    WHEN Crime_Classification = "1" THEN "Serious Crime (Part 1)"
    WHEN Crime_Classification = "2" THEN "Less Serious Crime (Part 2)"
    ELSE "Other"
END;

###############
# Column adjustment: Time_Occurred
# Time_Occurred is off showing hours in the middle part of time where minutes should be
###############

CREATE TABLE crime_data_time AS
SELECT DISTINCT * FROM `home_schema`.`crime_data`;

UPDATE crime_data_time
SET Time_Occurred = SEC_TO_TIME(
    MID(Time_Occurred, 4, 2) * 3600 +  -- original middle field is hours
    RIGHT(Time_Occurred, 2) * 60 +       -- original last field is minutes
    LEFT(Time_Occurred, 2)             -- original first field is seconds
);

SELECT *
FROM crime_data_time;

UPDATE `home_schema`.`crime_data`
SET Time_Occurred = SEC_TO_TIME(
    MID(Time_Occurred, 4, 2) * 3600 +  -- original middle field is hours
    RIGHT(Time_Occurred, 2) * 60 +       -- original last field is minutes
    LEFT(Time_Occurred, 2)             -- original first field is seconds
);

SELECT *
FROM `home_schema`.`crime_data`;

DROP TABLE crime_data_time;

###############
# Column adjustment: MO_Codes
# Changing blanks to Unknown
###############

UPDATE `home_schema`.`crime_data`
SET MO_Codes = "Unknown"
WHERE MO_Codes = "";

###############
# Column adjustment: Premises_Description
# Column was all caps, update to capitalize only first letter
###############

UPDATE `home_schema`.`crime_data`
SET Premises_Description = CONCAT(
    UPPER(LEFT(Premises_Description, 1)),
    LOWER(SUBSTRING(Premises_Description, 2))
);

###############
# Column adjustment: Weapon_Used_Description
# Column was all caps, update to capitalize only first letter
###############

UPDATE `home_schema`.`crime_data`
SET Weapon_Used_Description = CONCAT(
    UPPER(LEFT(Weapon_Used_Description, 1)),
    LOWER(SUBSTRING(Weapon_Used_Description, 2))
);

SELECT DISTINCT Weapon_Used_Description
FROM `home_schema`.`crime_data`;

UPDATE `home_schema`.`crime_data`
SET Weapon_Used_Description = NULL
WHERE Weapon_Used_Description = "";

###############
# Column adjustment: Status_Code, Status_Description
# Changing Status_Code to be more readible
# Deleting Status_Description and changing Status_Code to Status_Description
###############

SELECT DISTINCT Status_Code
FROM `home_schema`.`crime_data`;

ALTER TABLE `home_schema`.`crime_data`
MODIFY COLUMN Status_Code VARCHAR(50);

UPDATE `home_schema`.`crime_data`
SET Status_Code = CASE
    WHEN Status_Code = "AA" THEN "Adult Arrested"
    WHEN Status_Code = "AO" THEN "Adult Other"
    WHEN Status_Code = "JA" THEN "Juvenile Arrested"
    WHEN Status_Code = "JO" THEN "Juvenile Other"
    WHEN Status_Code = "IC" THEN "Investigation Continuing"
    WHEN Status_Code = "CC" THEN "Crime Cleared"
    ELSE Status_Code
END;

ALTER TABLE `home_schema`.`crime_data`
DROP COLUMN Status_Description;

ALTER TABLE `home_schema`.`crime_data`
CHANGE COLUMN Status_Code Status_Description VARCHAR(50);

SELECT DISTINCT Status_Description
FROM `home_schema`.`crime_data`;

UPDATE `home_schema`.`crime_data`
SET Status_Description = "Unknown"
WHERE Status_Description = "";

SELECT DISTINCT Status_Description
FROM `home_schema`.`crime_data`;

###############
# Column adjustment: Location
# Many spaces between words in location
###############

UPDATE `home_schema`.`crime_data`
SET Location = TRIM(Location);

UPDATE `home_schema`.`crime_data`
SET Location = REGEXP_REPLACE(Location, ' +', ' ');


###############
# Column adjustment: Nearest_Cross_Street
# Same as Location, many spaces between words
###############

UPDATE `home_schema`.`crime_data`
SET Nearest_Cross_Street = TRIM(Nearest_Cross_Street);

UPDATE `home_schema`.`crime_data`
SET Nearest_Cross_Street = REGEXP_REPLACE(Nearest_Cross_Street, ' +', ' ');

###############
# Removing Duplicates
###############

CREATE TABLE crime_data_clean AS
SELECT DISTINCT * FROM `home_schema`.`crime_data`;

SELECT *
FROM crime_data_clean;

SELECT count(*) AS totalrows
FROM crime_data_clean;

DROP TABLE `home_schema`.`crime_data`;

RENAME TABLE crime_data_clean TO crime_data;

###############
# Final table
###############

SELECT *
FROM crime_data;