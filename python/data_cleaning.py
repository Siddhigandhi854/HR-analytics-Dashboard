"""
HR Analytics Dashboard - Data Cleaning & ETL Pipeline
Author: Senior Python Data Engineer
Date: July 2026

This module provides a production-grade ETL (Extract, Transform, Load) pipeline 
for importing, validating, cleaning, and engineering the IBM HR Attrition dataset.
It features comprehensive logging, robust exception handling, and custom validation checks.
"""

import os
import sys
import logging
import pandas as pd
import numpy as np
import requests

# -------------------------------------------------------------------------
# Logging Configuration
# -------------------------------------------------------------------------
LOG_DIR = os.path.dirname(os.path.abspath(__file__))
LOG_FILE = os.path.join(LOG_DIR, "etl_pipeline.log")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] (%(filename)s:%(lineno)d) - %(message)s",
    handlers=[
        logging.FileHandler(LOG_FILE, mode="w"),
        logging.StreamHandler(sys.stdout)
    ]
)
logger = logging.getLogger(__name__)

# -------------------------------------------------------------------------
# Configuration Constants
# -------------------------------------------------------------------------
DATASET_URL = "https://raw.githubusercontent.com/pplonski/datasets-for-start/refs/heads/master/employee_attrition/HR-Employee-Attrition-All.csv"
WORKSPACE_DIR = os.path.dirname(LOG_DIR)
RAW_FILE_PATH = os.path.join(WORKSPACE_DIR, "dataset", "WA_Fn-UseC_-HR-Employee-Attrition.csv")
CLEANED_FILE_PATH = os.path.join(WORKSPACE_DIR, "dataset", "cleaned_hr_data.csv")

# Required columns for data schema validation
REQUIRED_COLUMNS = [
    "Age", "Attrition", "BusinessTravel", "Department", "DistanceFromHome",
    "Education", "EmployeeNumber", "EnvironmentSatisfaction", "Gender",
    "JobRole", "JobSatisfaction", "MaritalStatus", "MonthlyIncome",
    "OverTime", "PerformanceRating", "TotalWorkingYears", "TrainingTimesLastYear",
    "WorkLifeBalance", "YearsAtCompany"
]

# -------------------------------------------------------------------------
# ETL Functions
# -------------------------------------------------------------------------

def download_raw_dataset(url: str, dest_path: str) -> None:
    """
    Downloads the raw dataset from a public raw GitHub URL if it doesn't exist locally.
    """
    if os.path.exists(dest_path):
        logger.info(f"Raw dataset already exists locally at: {dest_path}")
        return

    logger.info(f"Raw dataset not found locally. Initiating download from URL: {url}")
    try:
        os.makedirs(os.path.dirname(dest_path), exist_ok=True)
        response = requests.get(url, timeout=15)
        response.raise_for_status()
        
        with open(dest_path, "wb") as f:
            f.write(response.content)
        
        logger.info(f"Dataset successfully downloaded and saved to: {dest_path}")
    except requests.exceptions.RequestException as e:
        logger.error(f"Network error downloading the dataset: {str(e)}")
        raise RuntimeError("Failed to download raw dataset. Pipeline aborted.") from e
    except IOError as e:
        logger.error(f"File writing error: {str(e)}")
        raise RuntimeError("Failed to save downloaded dataset. Pipeline aborted.") from e


def load_data(file_path: str) -> pd.DataFrame:
    """
    Loads raw CSV dataset into a pandas DataFrame.
    """
    logger.info(f"Loading raw data from: {file_path}")
    try:
        df = pd.read_csv(file_path)
        logger.info(f"Data loaded successfully. Shape: {df.shape}")
        return df
    except Exception as e:
        logger.critical(f"Critical error loading dataset: {str(e)}")
        raise


def validate_schema(df: pd.DataFrame) -> None:
    """
    Validates that the loaded DataFrame matches the required schema.
    """
    logger.info("Validating dataset columns against required schema...")
    missing_cols = [col for col in REQUIRED_COLUMNS if col not in df.columns]
    
    if missing_cols:
        logger.error(f"Schema validation failed! Missing columns: {missing_cols}")
        raise ValueError(f"Input data is missing required columns: {missing_cols}")
    
    logger.info("Schema validation successful. All required fields are present.")


def clean_data(df: pd.DataFrame) -> pd.DataFrame:
    """
    Cleans the dataset by removing duplicates, handling nulls, and standardizing datatypes.
    """
    logger.info("Starting data cleaning process...")
    cleaned_df = df.copy()

    # 1. Remove duplicate Employee IDs (EmployeeNumber)
    initial_rows = len(cleaned_df)
    cleaned_df.drop_duplicates(subset=["EmployeeNumber"], inplace=True)
    duplicate_count = initial_rows - len(cleaned_df)
    if duplicate_count > 0:
        logger.warning(f"Removed {duplicate_count} duplicate employee records.")
    else:
        logger.info("No duplicate employee records detected.")

    # 2. Check and handle missing values
    null_summary = cleaned_df[REQUIRED_COLUMNS].isnull().sum()
    null_cols = null_summary[null_summary > 0]
    
    if not null_cols.empty:
        logger.warning(f"Missing values detected: \n{null_cols}")
        for col in null_cols.index:
            if cleaned_df[col].dtype in [np.float64, np.int64]:
                median_val = cleaned_df[col].median()
                cleaned_df[col].fillna(median_val, inplace=True)
                logger.info(f"Imputed missing values in '{col}' with median: {median_val}")
            else:
                mode_val = cleaned_df[col].mode()[0]
                cleaned_df[col].fillna(mode_val, inplace=True)
                logger.info(f"Imputed missing values in '{col}' with mode: {mode_val}")
    else:
        logger.info("Zero null values detected across all key dimensions.")

    # 3. Standardize column data types
    logger.info("Performing explicit datatype conversions...")
    cleaned_df["EmployeeNumber"] = cleaned_df["EmployeeNumber"].astype(str)
    cleaned_df["Age"] = cleaned_df["Age"].astype(int)
    cleaned_df["MonthlyIncome"] = cleaned_df["MonthlyIncome"].astype(float)
    cleaned_df["YearsAtCompany"] = cleaned_df["YearsAtCompany"].astype(int)
    cleaned_df["TotalWorkingYears"] = cleaned_df["TotalWorkingYears"].astype(int)

    return cleaned_df


def engineer_features(df: pd.DataFrame) -> pd.DataFrame:
    """
    Engineers target features: flags, age groups, experience bands, and compensation tiers.
    """
    logger.info("Beginning feature engineering...")
    df_engineered = df.copy()

    # 1. Attrition Flag (Numeric Conversion for aggregated DAX checks)
    df_engineered["AttritionFlag"] = df_engineered["Attrition"].apply(lambda x: 1 if str(x).strip().lower() == "yes" else 0)
    logger.info("Created 'AttritionFlag' (Binary 1/0).")

    # 2. Age Binning (Age Groups)
    def categorize_age(age):
        if age <= 25: return "18-25"
        elif age <= 35: return "26-35"
        elif age <= 45: return "36-45"
        elif age <= 55: return "46-55"
        else: return "55+"
    df_engineered["AgeGroup"] = df_engineered["Age"].apply(categorize_age)
    logger.info("Created 'AgeGroup' bins.")

    # 3. Experience Binning (TotalWorkingYears)
    def categorize_experience(years):
        if years <= 2: return "0-2 Years"
        elif years <= 5: return "3-5 Years"
        elif years <= 10: return "6-10 Years"
        else: return "10+ Years"
    df_engineered["ExperienceGroup"] = df_engineered["TotalWorkingYears"].apply(categorize_experience)
    logger.info("Created 'ExperienceGroup' bins.")

    # 4. Salary Binning (MonthlyIncome)
    def categorize_salary(income):
        if income < 5000: return "Low (<$5k)"
        elif income <= 10000: return "Medium ($5k-$10k)"
        else: return "High (>$10k)"
    df_engineered["SalaryBand"] = df_engineered["MonthlyIncome"].apply(categorize_salary)
    logger.info("Created 'SalaryBand' segments.")

    # 5. Label Mapping for survey ratings (Improves dashboard labeling)
    education_map = {1: "Below College", 2: "College", 3: "Bachelor", 4: "Master", 5: "Doctor"}
    rating_map = {1: "Low", 2: "Medium", 3: "High", 4: "Very High"}
    wlb_map = {1: "Bad", 2: "Good", 3: "Better", 4: "Best"}

    df_engineered["EducationLabel"] = df_engineered["Education"].map(education_map)
    df_engineered["JobSatisfactionLabel"] = df_engineered["JobSatisfaction"].map(rating_map)
    df_engineered["EnvSatisfactionLabel"] = df_engineered["EnvironmentSatisfaction"].map(rating_map)
    df_engineered["WorkLifeBalanceLabel"] = df_engineered["WorkLifeBalance"].map(wlb_map)
    
    logger.info("Mapped categorical levels to descriptive label columns.")
    return df_engineered


def save_dataset(df: pd.DataFrame, dest_path: str) -> None:
    """
    Saves the cleaned and engineered dataset to a CSV file.
    """
    logger.info(f"Saving final cleaned dataset to: {dest_path}")
    try:
        os.makedirs(os.path.dirname(dest_path), exist_ok=True)
        df.to_csv(dest_path, index=False)
        logger.info("Cleaned dataset saved successfully. ETL execution complete.")
    except Exception as e:
        logger.error(f"Failed to write clean CSV dataset: {str(e)}")
        raise

# -------------------------------------------------------------------------
# Execution Entry Point
# -------------------------------------------------------------------------

def main():
    logger.info("=========================================")
    logger.info("Starting HR Analytics ETL Pipeline")
    logger.info("=========================================")
    
    try:
        # 1. Download raw data if needed
        download_raw_dataset(DATASET_URL, RAW_FILE_PATH)
        
        # 2. Extract
        raw_df = load_data(RAW_FILE_PATH)
        
        # 3. Validate
        validate_schema(raw_df)
        
        # 4. Transform (Clean)
        cleaned_df = clean_data(raw_df)
        
        # 5. Transform (Feature Engineer)
        final_df = engineer_features(cleaned_df)
        
        # 6. Load (Save)
        save_dataset(final_df, CLEANED_FILE_PATH)
        
        logger.info("=========================================")
        logger.info("ETL PIPELINE EXECUTED SUCCESSFULLY")
        logger.info("=========================================")
        
    except Exception as e:
        logger.critical(f"ETL PIPELINE FAILED due to unhandled exception: {str(e)}")
        sys.exit(1)


if __name__ == "__main__":
    main()
