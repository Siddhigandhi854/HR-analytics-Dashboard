"""
Healthcare Analytics Dashboard - ETL Data Cleaning Pipeline
Author: Senior Healthcare Data Engineer
Description: Standardizes, validates, and cleans raw patient admission records.
             Performs date parsing, type conversions, and boundary checks.
"""

import os
import logging
import pandas as pd
import numpy as np
from datetime import datetime

# Configure Logging with standard enterprise format
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - [%(filename)s:%(lineno)d] - %(message)s',
    handlers=[
        logging.FileHandler("etl_pipeline.log"),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger("HealthcareETL.DataCleaning")

class HealthcareCleaner:
    def __init__(self, input_path: str, output_path: str):
        """
        Initialize the cleaner with input and output file paths.
        """
        self.input_path = input_path
        self.output_path = output_path
        self.df = None

    def load_data(self) -> pd.DataFrame:
        """
        Extract: Load the dataset from the specified CSV path.
        """
        logger.info(f"Initiating data extraction from: {self.input_path}")
        try:
            if not os.path.exists(self.input_path):
                raise FileNotFoundError(f"Input file not found at {self.input_path}")
            
            self.df = pd.read_csv(self.input_path)
            logger.info(f"Data extracted successfully. Shape: {self.df.shape}")
            return self.df
        except Exception as e:
            logger.error(f"Error during data loading: {str(e)}", exc_info=True)
            raise

    def validate_schema(self) -> bool:
        """
        Data Validation: Verify all expected columns are present in the dataset.
        """
        required_columns = [
            "Patient ID", "Age", "Gender", "Hospital", "Doctor", "Department",
            "Diagnosis", "Treatment", "Admission Date", "Discharge Date",
            "Medical Cost", "Insurance", "City", "State", "Blood Group",
            "BMI", "Heart Rate", "Blood Pressure", "Diabetes", "Hypertension", "Outcome"
        ]
        
        logger.info("Validating schema requirements...")
        missing_cols = [col for col in required_columns if col not in self.df.columns]
        
        if missing_cols:
            logger.error(f"Schema validation failed. Missing columns: {missing_cols}")
            return False
            
        logger.info("Schema validation passed.")
        return True

    def clean_data(self) -> pd.DataFrame:
        """
        Transform: Standardize datatypes, handle duplicates, nulls, and anomalies.
        """
        if self.df is None:
            raise ValueError("No data loaded. Call load_data() first.")

        try:
            logger.info("Initiating Data Cleaning process...")

            # 1. Duplicate Removal
            initial_rows = len(self.df)
            self.df.drop_duplicates(inplace=True)
            logger.info(f"Duplicate removal complete. Removed {initial_rows - len(self.df)} rows.")

            # 2. Datatype Standardization
            logger.info("Converting and standardizing datatypes...")
            self.df["Patient ID"] = self.df["Patient ID"].astype(str).str.strip()
            self.df["Gender"] = self.df["Gender"].astype(str).str.capitalize()
            self.df["Insurance"] = self.df["Insurance"].fillna("Self-Pay").astype(str)
            
            # Numeric conversions with coercion
            self.df["Age"] = pd.to_numeric(self.df["Age"], errors='coerce')
            self.df["Medical Cost"] = pd.to_numeric(self.df["Medical Cost"], errors='coerce')
            self.df["BMI"] = pd.to_numeric(self.df["BMI"], errors='coerce')
            self.df["Heart Rate"] = pd.to_numeric(self.df["Heart Rate"], errors='coerce')

            # Binary flags
            self.df["Diabetes"] = pd.to_numeric(self.df["Diabetes"], errors='coerce').fillna(0).astype(int)
            self.df["Hypertension"] = pd.to_numeric(self.df["Hypertension"], errors='coerce').fillna(0).astype(int)

            # Date conversions
            logger.info("Parsing dates and computing Length of Stay...")
            self.df["Admission Date"] = pd.to_datetime(self.df["Admission Date"], errors='coerce')
            self.df["Discharge Date"] = pd.to_datetime(self.df["Discharge Date"], errors='coerce')

            # 3. Missing Value Imputation
            logger.info("Handling missing values...")
            # Median imputation for metrics, mode for categories
            self.df["Age"] = self.df["Age"].fillna(self.df["Age"].median()).astype(int)
            self.df["BMI"] = self.df["BMI"].fillna(self.df["BMI"].median())
            self.df["Heart Rate"] = self.df["Heart Rate"].fillna(self.df["Heart Rate"].median()).astype(int)
            self.df["Medical Cost"] = self.df["Medical Cost"].fillna(self.df["Medical Cost"].median())
            
            self.df["Diagnosis"] = self.df["Diagnosis"].fillna("Unspecified")
            self.df["Treatment"] = self.df["Treatment"].fillna("Observation")
            self.df["Outcome"] = self.df["Outcome"].fillna("Inconclusive")

            # 4. Outlier & Clinical Boundary Validation
            logger.info("Applying clinical boundary validations...")
            # Filter out invalid ages or physiological out-of-bounds
            self.df = self.df[
                (self.df["Age"] >= 0) & (self.df["Age"] <= 120) &
                (self.df["BMI"] >= 10) & (self.df["BMI"] <= 60) &
                (self.df["Heart Rate"] >= 30) & (self.df["Heart Rate"] <= 220)
            ]

            # 5. Length of Stay (LOS) Calculation & Validation
            # Drop invalid chronological entries (Discharge before Admission)
            invalid_dates = self.df[self.df["Discharge Date"] < self.df["Admission Date"]]
            if not invalid_dates.empty:
                logger.warning(f"Dropping {len(invalid_dates)} records with invalid chronological dates.")
                self.df = self.df[self.df["Discharge Date"] >= self.df["Admission Date"]]

            # Compute Length of Stay
            self.df["Length of Stay"] = (self.df["Discharge Date"] - self.df["Admission Date"]).dt.days
            # Minimum length of stay is 0 (same day discharge)
            self.df["Length of Stay"] = self.df["Length of Stay"].apply(lambda x: max(0, int(x)))

            logger.info(f"Data cleaning complete. Cleaned Shape: {self.df.shape}")
            return self.df
        except Exception as e:
            logger.error(f"Error occurred during data cleaning: {str(e)}", exc_info=True)
            raise

    def save_data(self) -> None:
        """
        Load: Save the cleaned dataset to the output directory.
        """
        try:
            logger.info(f"Saving cleaned dataset to: {self.output_path}")
            os.makedirs(os.path.dirname(self.output_path), exist_ok=True)
            self.df.to_csv(self.output_path, index=False)
            logger.info("Cleaned dataset saved successfully.")
        except Exception as e:
            logger.error(f"Failed to save data: {str(e)}", exc_info=True)
            raise

if __name__ == "__main__":
    # Test script locally when executed directly
    INPUT_FILE = "c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset/healthcare_admissions.csv"
    OUTPUT_FILE = "c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset/cleaned_healthcare_admissions.csv"
    
    cleaner = HealthcareCleaner(INPUT_FILE, OUTPUT_FILE)
    cleaner.load_data()
    if cleaner.validate_schema():
        cleaner.clean_data()
        cleaner.save_data()
