-- =========================================================================
-- SQL Script: business_queries.sql
-- Author: Senior SQL Developer / Data Architect
-- Date: July 2026
-- Description: A library of 50 enterprise-grade, interview-level SQL 
--              queries demonstrating aggregations, CTEs, Window Functions, 
--              CASE logic, Views, and Stored Procedures for HR Analytics.
-- Target Engine: Microsoft SQL Server (T-SQL)
-- =========================================================================

USE HR_Analytics_DB;
GO

-- =========================================================================
-- PART 1: BASIC & AGGREGATION QUERIES (GROUP BY, HAVING, COUNT, AVG)
-- =========================================================================

-- Query 1: Total headcount and overall attrition count
SELECT 
    COUNT(*) AS Total_Employees,
    SUM(AttritionFlag) AS Total_Attrition_Count
FROM dbo.Fact_HR_Employee;

-- Query 2: Attrition rate by department
SELECT 
    Department,
    COUNT(*) AS Total_Employees,
    SUM(AttritionFlag) AS Attrition_Count,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY Department;

-- Query 3: Departments with attrition rates higher than 15% (HAVING clause)
SELECT 
    Department,
    COUNT(*) AS Total_Employees,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY Department
HAVING (SUM(AttritionFlag) * 100.0 / COUNT(*)) > 15.0;

-- Query 4: Average monthly income and tenure by department
SELECT 
    Department,
    CAST(AVG(MonthlyIncome) AS DECIMAL(10,2)) AS Avg_Monthly_Income,
    CAST(AVG(CAST(YearsAtCompany AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Avg_Tenure_Years
FROM dbo.Fact_HR_Employee
GROUP BY Department;

-- Query 5: Headcount and attrition rate by gender
SELECT 
    Gender,
    COUNT(*) AS Headcount,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY Gender;

-- Query 6: Average job satisfaction and work-life balance per job role
SELECT 
    JobRole,
    CAST(AVG(CAST(JobSatisfaction AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Avg_Job_Satisfaction,
    CAST(AVG(CAST(WorkLifeBalance AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Avg_Work_Life_Balance
FROM dbo.Fact_HR_Employee
GROUP BY JobRole;

-- Query 7: Attrition rate grouped by marital status
SELECT 
    MaritalStatus,
    COUNT(*) AS Headcount,
    SUM(AttritionFlag) AS Attrition_Count,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY MaritalStatus;

-- Query 8: Average distance from home for active vs. terminated employees
SELECT 
    Attrition,
    CAST(AVG(CAST(DistanceFromHome AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Avg_Commute_Distance
FROM dbo.Fact_HR_Employee
GROUP BY Attrition;

-- Query 9: Total salary payout by job role ordered by highest spend
SELECT 
    JobRole,
    SUM(MonthlyIncome) AS Total_Monthly_Salary_Payout
FROM dbo.Fact_HR_Employee
GROUP BY JobRole
ORDER BY Total_Monthly_Salary_Payout DESC;

-- Query 10: Count of employees who have spent over 10 years at the company by role
SELECT 
    JobRole,
    COUNT(*) AS Long_Tenure_Count
FROM dbo.Fact_HR_Employee
WHERE YearsAtCompany > 10
GROUP BY JobRole
ORDER BY Long_Tenure_Count DESC;


-- =========================================================================
-- PART 2: CONDITIONAL LOGIC & BINNING (CASE WHEN)
-- =========================================================================

-- Query 11: Categorizing employees into custom Age Groups
SELECT 
    Age,
    CASE 
        WHEN Age <= 25 THEN '18-25'
        WHEN Age <= 35 THEN '26-35'
        WHEN Age <= 45 THEN '36-45'
        WHEN Age <= 55 THEN '46-55'
        ELSE '55+'
    END AS Custom_Age_Group,
    COUNT(*) AS Headcount
FROM dbo.Fact_HR_Employee
GROUP BY Age, 
         CASE 
             WHEN Age <= 25 THEN '18-25'
             WHEN Age <= 35 THEN '26-35'
             WHEN Age <= 45 THEN '36-45'
             WHEN Age <= 55 THEN '46-55'
             ELSE '55+'
         END
ORDER BY Custom_Age_Group;

-- Query 12: Attrition rate by custom salary brackets
SELECT 
    CASE 
        WHEN MonthlyIncome < 5000 THEN 'Low (<$5k)'
        WHEN MonthlyIncome <= 10000 THEN 'Medium ($5k-$10k)'
        ELSE 'High (>$10k)'
    END AS Income_Bracket,
    COUNT(*) AS Headcount,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY CASE 
             WHEN MonthlyIncome < 5000 THEN 'Low (<$5k)'
             WHEN MonthlyIncome <= 10000 THEN 'Medium ($5k-$10k)'
             ELSE 'High (>$10k)'
         END;

-- Query 13: Normalizing Business Travel strings using CASE
SELECT 
    BusinessTravel,
    CASE 
        WHEN BusinessTravel = 'Travel_Rarely' THEN 'Occasional Travel'
        WHEN BusinessTravel = 'Travel_Frequently' THEN 'Heavy Travel'
        ELSE 'No Travel Required'
    END AS Normalized_Travel_Policy,
    COUNT(*) AS Employee_Count
FROM dbo.Fact_HR_Employee
GROUP BY BusinessTravel;

-- Query 14: Analyzing overtime attrition with high/low income flags
SELECT 
    OverTime,
    CASE WHEN MonthlyIncome < 5000 THEN 1 ELSE 0 END AS Is_Low_Income,
    COUNT(*) AS Headcount,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY OverTime, CASE WHEN MonthlyIncome < 5000 THEN 1 ELSE 0 END;

-- Query 15: Mapping education numerical levels to standard titles
SELECT 
    Education,
    CASE Education
        WHEN 1 THEN 'Below College'
        WHEN 2 THEN 'College'
        WHEN 3 THEN 'Bachelor'
        WHEN 4 THEN 'Master'
        ELSE 'Doctor'
    END AS Degree_Level,
    COUNT(*) AS Headcount
FROM dbo.Fact_HR_Employee
GROUP BY Education;

-- Query 16: Dynamic performance scoring flag
SELECT 
    EmployeeID,
    PerformanceRating,
    CASE 
        WHEN PerformanceRating = 4 THEN 'Outstanding'
        WHEN PerformanceRating = 3 THEN 'Meets Expectations'
        ELSE 'Requires Improvement'
    END AS Performance_Tier
FROM dbo.Fact_HR_Employee;

-- Query 17: Flagging employees with long commutes (Remote candidates)
SELECT 
    EmployeeID,
    DistanceFromHome,
    CASE 
        WHEN DistanceFromHome > 20 THEN 'High Commute Time'
        WHEN DistanceFromHome BETWEEN 10 AND 20 THEN 'Moderate Commute Time'
        ELSE 'Low Commute Time'
    END AS Commute_Risk
FROM dbo.Fact_HR_Employee;

-- Query 18: Quantifying work-life balance surveys
SELECT 
    WorkLifeBalance,
    CASE WorkLifeBalance
        WHEN 1 THEN 'Poor'
        WHEN 2 THEN 'Good'
        WHEN 3 THEN 'Excellent'
        ELSE 'Superb'
    END AS Work_Life_Review,
    COUNT(*) AS Count
FROM dbo.Fact_HR_Employee
GROUP BY WorkLifeBalance;

-- Query 19: Experience bands based on total professional working years
SELECT 
    CASE 
        WHEN TotalWorkingYears <= 2 THEN 'Junior (0-2 Yrs)'
        WHEN TotalWorkingYears <= 7 THEN 'Mid-level (3-7 Yrs)'
        WHEN TotalWorkingYears <= 15 THEN 'Senior (8-15 Yrs)'
        ELSE 'Executive (15+ Yrs)'
    END AS Professional_Tier,
    COUNT(*) AS Headcount,
    CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct
FROM dbo.Fact_HR_Employee
GROUP BY CASE 
             WHEN TotalWorkingYears <= 2 THEN 'Junior (0-2 Yrs)'
             WHEN TotalWorkingYears <= 7 THEN 'Mid-level (3-7 Yrs)'
             WHEN TotalWorkingYears <= 15 THEN 'Senior (8-15 Yrs)'
             ELSE 'Executive (15+ Yrs)'
         END;

-- Query 20: Identifying high-risk satisfaction metrics (Low satisfaction + low environment rating)
SELECT 
    EmployeeID,
    JobSatisfaction,
    EnvironmentSatisfaction,
    CASE 
        WHEN JobSatisfaction <= 2 AND EnvironmentSatisfaction <= 2 THEN 'CRITICAL RETENTION RISK'
        WHEN JobSatisfaction <= 2 OR EnvironmentSatisfaction <= 2 THEN 'MODERATE RISK'
        ELSE 'SATISFIED'
    END AS Risk_Classification
FROM dbo.Fact_HR_Employee;


-- =========================================================================
-- PART 3: COMMON TABLE EXPRESSIONS (CTE) & SUBQUERIES
-- =========================================================================

-- Query 21: CTE to calculate average salary and filter employees making above their department's average
WITH Dept_Avg_Salary AS (
    SELECT Department, AVG(MonthlyIncome) AS Avg_Income
    FROM dbo.Fact_HR_Employee
    GROUP BY Department
)
SELECT e.EmployeeID, e.Department, e.MonthlyIncome, d.Avg_Income
FROM dbo.Fact_HR_Employee e
JOIN Dept_Avg_Salary d ON e.Department = d.Department
WHERE e.MonthlyIncome > d.Avg_Income;

-- Query 22: CTE to compute department attrition rates and rank departments accordingly
WITH Dept_Attrition AS (
    SELECT 
        Department,
        COUNT(*) AS Headcount,
        SUM(AttritionFlag) AS Attrition_Count,
        SUM(AttritionFlag) * 100.0 / COUNT(*) AS Attrition_Rate
    FROM dbo.Fact_HR_Employee
    GROUP BY Department
)
SELECT Department, Headcount, Attrition_Count, Attrition_Rate,
       RANK() OVER (ORDER BY Attrition_Rate DESC) AS Attrition_Rank
FROM Dept_Attrition;

-- Query 23: CTE identifying top earners in each department (Salary > $15k)
WITH High_Earners AS (
    SELECT EmployeeID, Department, JobRole, MonthlyIncome
    FROM dbo.Fact_HR_Employee
    WHERE MonthlyIncome > 15000
)
SELECT * FROM High_Earners
WHERE Department = 'Research & Development';

-- Query 24: CTE isolating young employees (under 25) to review their overtime status
WITH Youth_Workforce AS (
    SELECT EmployeeID, Age, OverTime, AttritionFlag
    FROM dbo.Fact_HR_Employee
    WHERE Age <= 25
)
SELECT OverTime, COUNT(*) AS Headcount, SUM(AttritionFlag) AS Attrition_Count
FROM Youth_Workforce
GROUP BY OverTime;

-- Query 25: Subquery finding the employee with the maximum monthly income
SELECT EmployeeID, JobRole, Department, MonthlyIncome
FROM dbo.Fact_HR_Employee
WHERE MonthlyIncome = (SELECT MAX(MonthlyIncome) FROM dbo.Fact_HR_Employee);

-- Query 26: Subquery selecting all employees who have a lower salary than the overall median (approximation)
SELECT COUNT(*) AS Underpaid_Employees_Count
FROM dbo.Fact_HR_Employee
WHERE MonthlyIncome < (SELECT AVG(MonthlyIncome) FROM dbo.Fact_HR_Employee);

-- Query 27: CTE to analyze retention risks (low satisfaction and low training frequency)
WITH UnderTrained_Unsatisfied AS (
    SELECT EmployeeID, JobSatisfaction, TrainingTimesLastYear, AttritionFlag
    FROM dbo.Fact_HR_Employee
    WHERE JobSatisfaction <= 2 AND TrainingTimesLastYear <= 1
)
SELECT AttritionFlag, COUNT(*) AS Count
FROM UnderTrained_Unsatisfied
GROUP BY AttritionFlag;

-- Query 28: CTE comparing department size relative to the entire company
WITH Company_Total AS (
    SELECT COUNT(*) AS Grand_Total FROM dbo.Fact_HR_Employee
)
SELECT 
    Department,
    COUNT(*) AS Dept_Count,
    (COUNT(*) * 100.0 / (SELECT Grand_Total FROM Company_Total)) AS Dept_Share_Pct
FROM dbo.Fact_HR_Employee
GROUP BY Department;

-- Query 29: CTE auditing promotion timelines against tenure
WITH Tenure_vs_Satisfaction AS (
    SELECT EmployeeID, YearsAtCompany, JobSatisfaction, PerformanceRating
    FROM dbo.Fact_HR_Employee
    WHERE YearsAtCompany > 5
)
SELECT JobSatisfaction, AVG(CAST(PerformanceRating AS DECIMAL(10,2))) AS Avg_Performance
FROM Tenure_vs_Satisfaction
GROUP BY JobSatisfaction;

-- Query 30: CTE analyzing tenure cohorts (early stage vs. veteran attrition)
WITH Tenure_Cohorts AS (
    SELECT AttritionFlag,
           CASE 
               WHEN YearsAtCompany <= 2 THEN 'New Hires (0-2 Yrs)'
               WHEN YearsAtCompany <= 5 THEN 'Stabilized (3-5 Yrs)'
               ELSE 'Veterans (5+ Yrs)'
           END AS Cohort
    FROM dbo.Fact_HR_Employee
)
SELECT Cohort, COUNT(*) AS Total, SUM(AttritionFlag) AS Attrition_Count,
       CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate
FROM Tenure_Cohorts
GROUP BY Cohort;


-- =========================================================================
-- PART 4: WINDOW FUNCTIONS & ADVANCED ANALYTICS
-- =========================================================================

-- Query 31: Ranking employee salaries within their respective departments
SELECT 
    EmployeeID,
    Department,
    MonthlyIncome,
    DENSE_RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS Salary_Rank_In_Dept
FROM dbo.Fact_HR_Employee;

-- Query 32: Finding the top 3 highest-paid employees in each job role (DENSE_RANK)
WITH Ranked_Salaries AS (
    SELECT 
        EmployeeID,
        JobRole,
        MonthlyIncome,
        DENSE_RANK() OVER (PARTITION BY JobRole ORDER BY MonthlyIncome DESC) AS Rnk
    FROM dbo.Fact_HR_Employee
)
SELECT JobRole, EmployeeID, MonthlyIncome, Rnk
FROM Ranked_Salaries
WHERE Rnk <= 3;

-- Query 33: Cumulative salary payout distribution within departments
SELECT 
    EmployeeID,
    Department,
    MonthlyIncome,
    SUM(MonthlyIncome) OVER (PARTITION BY Department ORDER BY EmployeeID) AS Cumulative_Salary_Dept
FROM dbo.Fact_HR_Employee;

-- Query 34: Average salary of the department shown alongside individual salaries
SELECT 
    EmployeeID,
    Department,
    MonthlyIncome,
    AVG(MonthlyIncome) OVER (PARTITION BY Department) AS Dept_Average_Income,
    MonthlyIncome - AVG(MonthlyIncome) OVER (PARTITION BY Department) AS Salary_Variance_From_Avg
FROM dbo.Fact_HR_Employee;

-- Query 35: Standard deviation of monthly income across departments to assess pay equity
SELECT 
    EmployeeID,
    Department,
    MonthlyIncome,
    STDEV(MonthlyIncome) OVER (PARTITION BY Department) AS Salary_Standard_Deviation_Dept
FROM dbo.Fact_HR_Employee;

-- Query 36: Percentile ranking of employees based on monthly income
SELECT 
    EmployeeID,
    MonthlyIncome,
    PERCENT_RANK() OVER (ORDER BY MonthlyIncome) AS Income_Percentile
FROM dbo.Fact_HR_Employee;

-- Query 37: NTILE to split employees into 4 salary quartiles company-wide
SELECT 
    EmployeeID,
    MonthlyIncome,
    NTILE(4) OVER (ORDER BY MonthlyIncome) AS Salary_Quartile
FROM dbo.Fact_HR_Employee;

-- Query 38: Lead & Lag functions to analyze salary increments relative to next employee id (simulated)
SELECT 
    EmployeeID,
    MonthlyIncome,
    LAG(MonthlyIncome, 1, 0) OVER (ORDER BY EmployeeID) AS Prev_Employee_Salary,
    LEAD(MonthlyIncome, 1, 0) OVER (ORDER BY EmployeeID) AS Next_Employee_Salary
FROM dbo.Fact_HR_Employee;

-- Query 39: Number of active employees running count partitioned by department
SELECT 
    EmployeeID,
    Department,
    COUNT(EmployeeID) OVER (PARTITION BY Department ORDER BY EmployeeID) AS Running_Headcount_Dept
FROM dbo.Fact_HR_Employee;

-- Query 40: Max monthly income in an employee's department compared to their own salary
SELECT 
    EmployeeID,
    Department,
    MonthlyIncome,
    MAX(MonthlyIncome) OVER (PARTITION BY Department) AS Max_Salary_In_Dept,
    MAX(MonthlyIncome) OVER (PARTITION BY Department) - MonthlyIncome AS Gap_To_Max_Earner
FROM dbo.Fact_HR_Employee;


-- =========================================================================
-- PART 5: VIEWS FOR POWER BI INTEGRATION
-- =========================================================================

-- Query 41: Creating a View for attrition demographics
GO
CREATE OR ALTER VIEW dbo.v_Attrition_Demographics AS
SELECT 
    EmployeeID,
    Age,
    AgeGroup,
    Gender,
    MaritalStatus,
    AttritionFlag,
    DistanceFromHome,
    OverTime
FROM dbo.Fact_HR_Employee;
GO

SELECT TOP 5 * FROM dbo.v_Attrition_Demographics;

-- Query 42: Creating a View for department performance benchmarks
GO
CREATE OR ALTER VIEW dbo.v_Department_Performance AS
SELECT 
    Department,
    COUNT(EmployeeID) AS Headcount,
    AVG(MonthlyIncome) AS Avg_Monthly_Income,
    AVG(CAST(PerformanceRating AS DECIMAL(10,2))) AS Avg_Performance_Rating,
    AVG(CAST(JobSatisfaction AS DECIMAL(10,2))) AS Avg_Job_Satisfaction
FROM dbo.Fact_HR_Employee
GROUP BY Department;
GO

SELECT * FROM dbo.v_Department_Performance;

-- Query 43: Creating a View for compensation metrics
GO
CREATE OR ALTER VIEW dbo.v_Compensation_Analysis AS
SELECT 
    EmployeeID,
    JobRole,
    Department,
    MonthlyIncome,
    SalaryBand,
    PerformanceRating,
    TotalWorkingYears
FROM dbo.Fact_HR_Employee;
GO

SELECT TOP 5 * FROM dbo.v_Compensation_Analysis;

-- Query 44: Creating a View for work-life survey summaries
GO
CREATE OR ALTER VIEW dbo.v_WorkLife_Satisfaction AS
SELECT 
    EmployeeID,
    JobSatisfactionLabel,
    EnvSatisfactionLabel,
    WorkLifeBalanceLabel,
    AttritionFlag
FROM dbo.Fact_HR_Employee;
GO

SELECT TOP 5 * FROM dbo.v_WorkLife_Satisfaction;

-- Query 45: Creating a View filtering active employees only
GO
CREATE OR ALTER VIEW dbo.v_Active_Employees AS
SELECT * 
FROM dbo.Fact_HR_Employee
WHERE Attrition = 'No';
GO

SELECT COUNT(*) AS ActiveCount FROM dbo.v_Active_Employees;


-- =========================================================================
-- PART 6: STORED PROCEDURES & DYNAMIC METRICS
-- =========================================================================

-- Query 46: Stored Procedure to extract attrition statistics for a specific department
GO
CREATE OR ALTER PROCEDURE dbo.GetDepartmentAttritionStats
    @DeptName VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        Department,
        COUNT(*) AS Total_Headcount,
        SUM(AttritionFlag) AS Departures,
        CAST(SUM(AttritionFlag) * 100.0 / COUNT(*) AS DECIMAL(10,2)) AS Attrition_Rate_Pct,
        CAST(AVG(MonthlyIncome) AS DECIMAL(10,2)) AS Avg_Salary
    FROM dbo.Fact_HR_Employee
    WHERE Department = @DeptName
    GROUP BY Department;
END;
GO

EXEC dbo.GetDepartmentAttritionStats @DeptName = 'Sales';

-- Query 47: Stored Procedure to list top N performers in the company
GO
CREATE OR ALTER PROCEDURE dbo.GetTopPerformers
    @TopLimit INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@TopLimit)
        EmployeeID,
        Department,
        JobRole,
        PerformanceRating,
        MonthlyIncome
    FROM dbo.Fact_HR_Employee
    ORDER BY PerformanceRating DESC, MonthlyIncome DESC;
END;
GO

EXEC dbo.GetTopPerformers @TopLimit = 5;

-- Query 48: Stored Procedure to retrieve risk profile for long distance commuters
GO
CREATE OR ALTER PROCEDURE dbo.GetCommuteRiskProfile
    @MinDistance INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        EmployeeID,
        DistanceFromHome,
        JobRole,
        Attrition
    FROM dbo.Fact_HR_Employee
    WHERE DistanceFromHome >= @MinDistance
    ORDER BY DistanceFromHome DESC;
END;
GO

EXEC dbo.GetCommuteRiskProfile @MinDistance = 20;

-- Query 49: Stored Procedure to calculate turnover cost projections based on department salary levels
GO
CREATE OR ALTER PROCEDURE dbo.CalculateEstimatedTurnoverCost
    @DeptName VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Estimating turnover cost as 1.5x the annual salary of departed employees
    SELECT 
        Department,
        SUM(AttritionFlag) AS Attrition_Count,
        SUM(MonthlyIncome * 12 * AttritionFlag) AS Annual_Salary_Lost,
        SUM(MonthlyIncome * 12 * 1.5 * AttritionFlag) AS Estimated_Turnover_Cost_USD
    FROM dbo.Fact_HR_Employee
    WHERE Department = @DeptName
    GROUP BY Department;
END;
GO

EXEC dbo.CalculateEstimatedTurnoverCost @DeptName = 'Research & Development';

-- Query 50: Dynamic parameter script to search employees based on custom filters (Satisfaction levels)
GO
CREATE OR ALTER PROCEDURE dbo.SearchEmployeesBySatisfaction
    @MinSatisfaction INT,
    @MinEnvSatisfaction INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        EmployeeID,
        Department,
        JobRole,
        JobSatisfaction,
        EnvironmentSatisfaction
    FROM dbo.Fact_HR_Employee
    WHERE JobSatisfaction >= @MinSatisfaction 
      AND EnvironmentSatisfaction >= @MinEnvSatisfaction;
END;
GO

EXEC dbo.SearchEmployeesBySatisfaction @MinSatisfaction = 3, @MinEnvSatisfaction = 3;
GO
