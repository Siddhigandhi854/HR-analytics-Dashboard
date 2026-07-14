-- =========================================================================
-- SQL Script: insert_data.sql
-- Author: Senior SQL Developer
-- Date: July 2026
-- Description: DML script to load data into Fact_HR_Employee.
--              Includes bulk insert from CSV and a sample insert fallback.
-- Target Engine: Microsoft SQL Server (T-SQL)
-- =========================================================================

USE HR_Analytics_DB;
GO

-- Clear existing data for clean execution
TRUNCATE TABLE dbo.Fact_HR_Employee;
GO

-- =========================================================================
-- METHOD 1: Bulk Ingestion from Cleaned CSV
-- =========================================================================
/*
IMPORTANT: Update the file path to point to your local workspace location.
Note that SQL Server requires an absolute path accessible by the SQL Server service account.
*/

-- UNCOMMENT below to run bulk insert:
/*
BULK INSERT dbo.Fact_HR_Employee
FROM 'C:\Users\siddh\OneDrive\Desktop\HR Analytics Dashboard (Power BI)\dataset\cleaned_hr_data.csv'
WITH (
    FIRSTROW = 2,           -- Skip the header row containing column names
    FIELDTERMINATOR = ',',  -- CSV comma separator
    ROWTERMINATOR = '\n',   -- Newline character
    TABLOCK                 -- Apply table-level lock for performance
);
GO
*/

-- =========================================================================
-- METHOD 2: Fallback Sample Inserts (For direct verification and testing)
-- =========================================================================
PRINT 'Inserting sample verification records...';

INSERT INTO dbo.Fact_HR_Employee (
    EmployeeID, Age, Gender, Department, JobRole, Education, EducationLabel, 
    MaritalStatus, MonthlyIncome, BusinessTravel, DistanceFromHome, YearsAtCompany, 
    TotalWorkingYears, TrainingTimesLastYear, PerformanceRating, JobSatisfaction, 
    JobSatisfactionLabel, EnvironmentSatisfaction, EnvSatisfactionLabel, 
    WorkLifeBalance, WorkLifeBalanceLabel, Attrition, AttritionFlag, OverTime, 
    AgeGroup, ExperienceGroup, SalaryBand
) VALUES 
(1, 41, 'Female', 'Sales', 'Sales Executive', 2, 'College', 'Single', 5993.00, 'Travel_Rarely', 1, 6, 8, 0, 3, 4, 'Very High', 2, 'Medium', 1, 'Bad', 'Yes', 1, 'Yes', '36-45', '6-10 Years', 'Medium ($5k-$10k)'),
(2, 49, 'Male', 'Research & Development', 'Research Scientist', 1, 'Below College', 'Married', 5130.00, 'Travel_Frequently', 8, 10, 10, 3, 4, 2, 'Medium', 3, 'High', 3, 'Better', 'No', 0, 'No', '46-55', '6-10 Years', 'Medium ($5k-$10k)'),
(3, 37, 'Male', 'Research & Development', 'Laboratory Technician', 4, 'Master', 'Single', 2090.00, 'Travel_Rarely', 2, 0, 7, 3, 3, 3, 'High', 4, 'Very High', 3, 'Better', 'Yes', 1, 'Yes', '36-45', '6-10 Years', 'Low (<$5k)'),
(4, 33, 'Female', 'Research & Development', 'Research Scientist', 4, 'Master', 'Married', 2909.00, 'Travel_Frequently', 3, 8, 8, 3, 3, 3, 'High', 4, 'Very High', 3, 'Better', 'No', 0, 'Yes', '26-35', '6-10 Years', 'Low (<$5k)'),
(5, 27, 'Male', 'Research & Development', 'Laboratory Technician', 1, 'Below College', 'Married', 3468.00, 'Travel_Rarely', 2, 2, 6, 3, 3, 2, 'Medium', 1, 'Low', 3, 'Better', 'No', 0, 'No', '26-35', '6-10 Years', 'Low (<$5k)'),
(6, 32, 'Male', 'Research & Development', 'Laboratory Technician', 2, 'College', 'Single', 3068.00, 'Travel_Frequently', 2, 7, 8, 2, 3, 4, 'Very High', 4, 'Very High', 2, 'Good', 'No', 0, 'No', '26-35', '6-10 Years', 'Low (<$5k)'),
(7, 59, 'Female', 'Research & Development', 'Laboratory Technician', 3, 'Bachelor', 'Married', 2670.00, 'Travel_Rarely', 3, 1, 12, 3, 3, 1, 'Low', 3, 'High', 2, 'Good', 'No', 0, 'No', '55+', '10+ Years', 'Low (<$5k)'),
(8, 30, 'Male', 'Research & Development', 'Laboratory Technician', 1, 'Below College', 'Divorced', 2693.00, 'Travel_Rarely', 24, 1, 1, 2, 3, 3, 'High', 4, 'Very High', 3, 'Better', 'No', 0, 'No', '26-35', '0-2 Years', 'Low (<$5k)'),
(9, 38, 'Male', 'Research & Development', 'Manufacturing Director', 3, 'Bachelor', 'Single', 9526.00, 'Travel_Frequently', 23, 9, 10, 2, 3, 3, 'High', 4, 'Very High', 3, 'Better', 'No', 0, 'No', '36-45', '6-10 Years', 'Medium ($5k-$10k)'),
(10, 36, 'Male', 'Research & Development', 'Healthcare Representative', 3, 'Bachelor', 'Married', 5237.00, 'Travel_Rarely', 27, 7, 17, 3, 3, 3, 'High', 3, 'High', 2, 'Good', 'No', 0, 'No', '36-45', '10+ Years', 'Medium ($5k-$10k)');

PRINT 'Verification insert complete.';

-- Verify record counts
SELECT COUNT(*) AS LoadedRecordCount FROM dbo.Fact_HR_Employee;
GO
