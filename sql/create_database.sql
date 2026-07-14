-- =========================================================================
-- SQL Script: create_database.sql
-- Author: Senior SQL Developer
-- Date: July 2026
-- Description: DDL script to create the HR database, table schema, 
--              primary keys, constraints, and operational views.
-- Target Engine: Microsoft SQL Server (T-SQL)
-- =========================================================================

-- Create the database if it does not exist
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'HR_Analytics_DB')
BEGIN
    CREATE DATABASE HR_Analytics_DB;
END
GO

USE HR_Analytics_DB;
GO

-- Drop the table if it already exists (ensures clean schema deployment)
IF OBJECT_ID('dbo.Fact_HR_Employee', 'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.Fact_HR_Employee;
END
GO

-- Create the main employee fact table
CREATE TABLE dbo.Fact_HR_Employee (
    EmployeeID INT PRIMARY KEY,
    Age INT NOT NULL CHECK (Age >= 18 AND Age <= 80),
    Gender VARCHAR(20) NOT NULL CHECK (Gender IN ('Male', 'Female', 'Non-Binary')),
    Department VARCHAR(100) NOT NULL,
    JobRole VARCHAR(100) NOT NULL,
    Education INT NOT NULL CHECK (Education >= 1 AND Education <= 5),
    EducationLabel VARCHAR(50),
    MaritalStatus VARCHAR(20) NOT NULL CHECK (MaritalStatus IN ('Single', 'Married', 'Divorced')),
    MonthlyIncome DECIMAL(10, 2) NOT NULL CHECK (MonthlyIncome > 0),
    BusinessTravel VARCHAR(50) NOT NULL CHECK (BusinessTravel IN ('Travel_Rarely', 'Travel_Frequently', 'Non-Travel')),
    DistanceFromHome INT NOT NULL CHECK (DistanceFromHome >= 0),
    YearsAtCompany INT NOT NULL CHECK (YearsAtCompany >= 0),
    TotalWorkingYears INT NOT NULL CHECK (TotalWorkingYears >= 0),
    TrainingTimesLastYear INT NOT NULL CHECK (TrainingTimesLastYear >= 0),
    PerformanceRating INT NOT NULL CHECK (PerformanceRating >= 1 AND PerformanceRating <= 4),
    JobSatisfaction INT NOT NULL CHECK (JobSatisfaction >= 1 AND JobSatisfaction <= 4),
    JobSatisfactionLabel VARCHAR(50),
    EnvironmentSatisfaction INT NOT NULL CHECK (EnvironmentSatisfaction >= 1 AND EnvironmentSatisfaction <= 4),
    EnvSatisfactionLabel VARCHAR(50),
    WorkLifeBalance INT NOT NULL CHECK (WorkLifeBalance >= 1 AND WorkLifeBalance <= 4),
    WorkLifeBalanceLabel VARCHAR(50),
    Attrition VARCHAR(10) NOT NULL CHECK (Attrition IN ('Yes', 'No')),
    AttritionFlag INT NOT NULL CHECK (AttritionFlag IN (0, 1)),
    OverTime VARCHAR(10) NOT NULL CHECK (OverTime IN ('Yes', 'No')),
    AgeGroup VARCHAR(20),
    ExperienceGroup VARCHAR(50),
    SalaryBand VARCHAR(50),
    
    -- Ensuring logical integrity constraints
    CONSTRAINT CK_WorkingYears CHECK (TotalWorkingYears >= YearsAtCompany)
);
GO

-- Create index on Department and JobRole for performance optimization
CREATE INDEX IX_Employee_Dept_Role ON dbo.Fact_HR_Employee(Department, JobRole);
CREATE INDEX IX_Employee_Attrition ON dbo.Fact_HR_Employee(AttritionFlag);
GO

logger.info("Database and table schema created successfully.");
