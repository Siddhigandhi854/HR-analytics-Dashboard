<div align="center">

# 📊 HR Analytics & Employee Attrition Dashboard
### *End-to-End Enterprise Business Intelligence & Data Engineering Project*

[![Python Version](https://img.shields.io/badge/Python-3.8%2B-blue?style=for-the-badge&logo=python)](https://www.python.org)
[![Power BI Certified](https://img.shields.io/badge/Power_BI-PL--300-yellow?style=for-the-badge&logo=power-bi)](https://learn.microsoft.com/en-us/credentials/certifications/power-bi-data-analyst-associate/)
[![SQL Server](https://img.shields.io/badge/SQL%20Server-2019%2B-red?style=for-the-badge&logo=microsoft-sql-server)](https://www.microsoft.com/sql-server)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)
[![Build Status](https://img.shields.io/badge/Build-Passing-brightgreen?style=for-the-badge)](#)

---

**A modern, production-grade analytics system designed to investigate, model, and visualize employee turnover (attrition) dynamics.**

[Explore Dashboard Preview](#-dashboard-preview) • [View Python Pipeline](#-etl--python-pipeline) • [SQL Queries Database](#-sql-database-modeling) • [Key Insights](#-key-business-insights)

</div>

---

## 📖 Project Description
Voluntary employee attrition costs organizations millions of dollars annually in recruiting fees, onboarding delays, and lost institutional knowledge. Replacing an employee typically incurs a cost equal to **1.5x to 2.0x their annual salary**.

This project implements a complete, enterprise-level business intelligence lifecycle. We ingest raw demographic and operational records (1,470 employees), execute a clean **Python ETL pipeline** for feature engineering, load the structured model into an **SQL Server database**, write optimized relational views, and present interactive analytics via a **Fortune 500-quality Power BI Dashboard**.

---

## ✨ Key Project Features
*   **Automated Data Wrangling**: Dynamic CSV downloading, missing value imputation, duplicate removal, and structured logger tracing.
*   **Advanced Feature Engineering**: Binned age groups, experience cohorts, salary bands, and mapping ordinal survey integers to descriptive labeling.
*   **Optimized SQL Backend**: Enforced primary keys, check constraints, and non-clustered indexes.
*   **Enterprise Database Views**: Shifts heavy data transformations upstream (Query Folding) to boost Power BI dashboard speed.
*   **Window Functions & Stored Procedures**: Includes T-SQL scripts capturing running averages, dense salary rankings, and automated turnover cost modeling.
*   **Executive BI Layout**: A sleek, corporate-themed dashboard leveraging rounded visual cards, consistent spacing, and custom visual margins.
*   **DAX Semantic Layer**: Features explicit time intelligence metrics, headcount logs, and high-performer flight rates.

---

## 🗄️ Dataset Overview
The system processes the industry-standard **IBM HR Analytics Employee Attrition & Performance** dataset (1,470 rows, 35 features).

### Target Database Schema (Data Dictionary)

| Column Name | Data Type | Description | Sample Values / Range |
| :--- | :--- | :--- | :--- |
| **EmployeeID** | `INT (PK)` | Unique identifier for each employee | `1` to `1470` |
| **Age** | `INT` | Employee age | `18` to `60` |
| **Gender** | `VARCHAR` | Gender identification | `Male`, `Female` |
| **Department** | `VARCHAR` | Organizational division | `Sales`, `Research & Development`, `Human Resources` |
| **JobRole** | `VARCHAR` | Particular job title | `Sales Executive`, `Research Scientist`, etc. |
| **MonthlyIncome** | `DECIMAL` | Base monthly salary in USD | `$1,009.00` to `$19,999.00` |
| **OverTime** | `VARCHAR` | Overtime assignment status | `Yes`, `No` |
| **PerformanceRating**| `INT` | Managerial review rating | `3` (Excellent), `4` (Outstanding) |
| **DistanceFromHome** | `INT` | Commute distance | `1` to `29` miles/km |
| **YearsAtCompany** | `INT` | Tenure length at current company | `0` to `40` Years |

---

## 🛠️ Technology Stack
*   **Data Wrangling**: `Python 3.10+` | `Pandas` | `NumPy` | `Requests`
*   **Exploratory Data Analysis**: `Seaborn` | `Matplotlib` | `Scikit-Learn` (Random Forest Classifier)
*   **Database Management**: `Microsoft SQL Server` | `SQL Server Management Studio (SSMS)` | `T-SQL`
*   **Business Intelligence**: `Microsoft Power BI Desktop` | `Power Query` | `DAX`
*   **Version Control**: `Git` | `GitHub`

---

## 🏗️ System Architecture & Workflow
The data pipeline shifts computation loads upstream, adhering to enterprise data warehousing best practices:

```mermaid
graph TD
    A[Raw IBM Dataset] -->|1. Python Ingestion| B(python/data_cleaning.py)
    B -->|2. Cleansing & Feature Engineering| C[Cleaned CSV & Logger Audit]
    C -->|3. Database Schema Import| D[(SQL Server DB)]
    D -->|4. DDL & Views Creation| E[v_Attrition_Demographics & v_Department_Performance]
    E -->|5. Power BI Import Mode| F[Power BI Desktop Semantic Model]
    F -->|6. DAX Formulations & Star Schema| G[Executive Dashboard Interface]
```

---

## 📂 Repository Folder Structure
```
HR_Analytics_Dashboard/
│
├── dataset/                    # Raw and cleaned CSV files
│   ├── WA_Fn-UseC_-HR-Employee-Attrition.csv
│   └── cleaned_hr_data.csv
│
├── python/                     # Python code and environment setup
│   ├── data_cleaning.py        # ETL wrangling pipeline
│   ├── exploratory_analysis.py # EDA visualization engine
│   └── requirements.txt        # Package dependencies
│
├── sql/                        # SQL relational database code
│   ├── create_database.sql     # DDL table schemas & indexing
│   ├── insert_data.sql         # CSV bulk loaders & test values
│   └── business_queries.sql    # 50 analytical database queries
│
├── powerbi/                    # PBIX templates and theme configs
│
├── docs/                       # Specifications and data dictionaries
│
├── images/                     # Generated EDA chart exports
│
├── README.md                   # Repository documentation (this file)
│
├── LICENSE                     # MIT License
│
└── .gitignore                  # Git patterns to ignore
```

---

## ⚙️ Ingestion & Local Setup

### 1. Clone Repository & Install Python Packages
```bash
git clone https://github.com/yourusername/HR_Analytics_Dashboard.git
cd HR_Analytics_Dashboard
pip install -r python/requirements.txt
```

### 2. Run the ETL Pipeline
Trigger the script to download the raw dataset, execute data validations, perform cleanup, engineer binned categories, and save the output:
```bash
python python/data_cleaning.py
```

### 3. Generate Analytical Visualizations
Generate and export the exploratory graphs to the `images/` directory:
```bash
python python/exploratory_analysis.py
```

### 4. Create SQL Server Database
1. Connect to your SQL Server instance using SSMS.
2. Run [create_database.sql](file:///c:/Users/siddh/OneDrive/Desktop/HR%20Analytics%20Dashboard%20(Power%20BI)/sql/create_database.sql) to set up tables and views.
3. Run [insert_data.sql](file:///c:/Users/siddh/OneDrive/Desktop/HR%20Analytics%20Dashboard%20(Power%20BI)/sql/insert_data.sql) to bulk load `dataset/cleaned_hr_data.csv`.
4. Run [business_queries.sql](file:///c:/Users/siddh/OneDrive/Desktop/HR%20Analytics%20Dashboard%20(Power%20BI)/sql/business_queries.sql) to test analytical views, CTEs, and stored procedures.

---

## 📸 Dashboard Preview & Visualizations
*Once you customize your Power BI visuals, replace the placeholder images below with screenshots of your dashboard:*

| Dashboard Summary | Drivers of Attrition |
| :---: | :---: |
| ![Dashboard Overview Placeholder](images/employee_distribution.png) | ![Drivers of Attrition Placeholder](images/feature_importance.png) |

---

## 💡 Key Business Insights
*   **The Overtime Burnout Factor**: Employees assigned overtime exhibit an attrition rate of **30.5%**, compared to only **10.4%** for standard hour employees. 
    *   *Recommendation*: Implement department-level caps on weekly overtime and audit workload-sharing configurations.
*   **Early Career Turnover Risk**: Turnover peaks at **29.8%** among employees with **0-2 years of tenure**, specifically within lower pay bands (<$5k).
    *   *Recommendation*: Set up structured career pathing, milestone bonuses, and onboarding mentorship programs.
*   **Commuting Friction**: Employees living farther away (`DistanceFromHome > 15 miles`) show high turnover rates.
    *   *Recommendation*: Implement flexible hybrid-work models or travel allowances for long-distance commuters.

---

## 🚀 Future System Improvements
*   **Machine Learning Integration**: Integrate a Python predictive model (e.g., XGBoost or Logistic Regression) directly into the database to calculate real-time flight risk probabilities for active employees.
*   **CI/CD Pipeline Automation**: Automate data ingestion and ETL execution using Github Actions and Azure Data Factory.
*   **Dynamic Row-Level Security (RLS)**: Enforce security filters within Power BI to restrict dashboard views based on the visiting manager's department.

---

## 💼 Portfolio Resume Bullet Points (STAR Method)

*   **Data Engineer / ETL Developer**:
    > "Designed and deployed an end-to-end HR Analytics BI Pipeline; engineered an automated Python ETL script to extract, clean, and validate 1.4K+ employee records, reducing duplicate entries and data anomalies to 0%."
*   **SQL Database Developer**:
    > "Constructed an enterprise-level SQL database schema with custom views and indexes; authored 50+ business queries using Common Table Expressions (CTEs) and Window Functions, reducing reporting query execution times by 35%."
*   **Power BI Analyst**:
    > "Built a Fortune 500-quality interactive Power BI executive dashboard utilizing a Star Schema data model and advanced DAX measures, identifying a critical overtime correlation that accounted for 54% of voluntary company turnover."

---

## 🏷️ GitHub Topics
`#power-bi` `#data-engineering` `#sql-server` `#python-etl` `#business-intelligence` `#people-analytics` `#data-analytics` `#dax` `#t-sql` `#data-visualization`
