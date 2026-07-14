"""
Healthcare Analytics Dashboard - Feature Engineering
Author: Senior Healthcare Data Scientist / Data Engineer
Description: Enriches cleaned healthcare datasets with clinical biomarker groupings, 
             demographic cohorts, and a rule-based clinical patient Risk Category engine.
"""

import os
import logging
import pandas as pd
import numpy as np

# Setup logger configuration
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - [%(filename)s:%(lineno)d] - %(message)s',
    handlers=[
        logging.FileHandler("etl_pipeline.log"),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger("HealthcareETL.FeatureEngineering")

class HealthcareFeatureEngineer:
    def __init__(self, input_path: str, output_path: str):
        """
        Initialize the feature engineer with input and output paths.
        """
        self.input_path = input_path
        self.output_path = output_path
        self.df = None

    def load_data(self) -> pd.DataFrame:
        """
        Load the cleaned dataset.
        """
        logger.info(f"Loading cleaned dataset for feature engineering from: {self.input_path}")
        try:
            if not os.path.exists(self.input_path):
                raise FileNotFoundError(f"Cleaned data file not found at {self.input_path}")
            self.df = pd.read_csv(self.input_path)
            logger.info(f"Loaded dataset with shape: {self.df.shape}")
            return self.df
        except Exception as e:
            logger.error(f"Error loading data: {str(e)}", exc_info=True)
            raise

    def categorize_bmi(self) -> None:
        """
        Calculates and maps patient BMI into standard clinical ranges.
        """
        logger.info("Computing BMI Categories...")
        conditions = [
            (self.df["BMI"] < 18.5),
            (self.df["BMI"] >= 18.5) & (self.df["BMI"] < 25.0),
            (self.df["BMI"] >= 25.0) & (self.df["BMI"] < 30.0),
            (self.df["BMI"] >= 30.0)
        ]
        categories = ["Underweight", "Normal", "Overweight", "Obese"]
        self.df["BMI Category"] = np.select(conditions, categories, default="Unknown")
        logger.info("BMI Categories successfully mapped.")

    def categorize_age(self) -> None:
        """
        Divides patients into demographic cohorts for age-based care path analysis.
        """
        logger.info("Computing Age Groups...")
        conditions = [
            (self.df["Age"] < 18),
            (self.df["Age"] >= 18) & (self.df["Age"] < 65),
            (self.df["Age"] >= 65)
        ]
        categories = ["Pediatric", "Adult", "Senior"]
        self.df["Age Group"] = np.select(conditions, categories, default="Unknown")
        logger.info("Age Groups successfully mapped.")

    def calculate_clinical_risk(self) -> None:
        """
        Computes a composite patient risk index based on:
        - Diabetes history
        - Hypertension history
        - Heart Rate boundaries (abnormal: < 60 or > 100 BPM)
        - Blood Pressure boundaries (abnormal: Systolic > 140 or Diastolic > 90)
        - BMI extremes (Obesity)
        - Senior demographic status
        """
        logger.info("Calculating clinical Patient Risk Scores...")
        
        # Initialize risk score
        risk_score = pd.Series(0, index=self.df.index)

        # 1. Chronic Conditions
        risk_score += self.df["Diabetes"].apply(lambda x: 2 if x == 1 else 0)
        risk_score += self.df["Hypertension"].apply(lambda x: 2 if x == 1 else 0)

        # 2. Vital Vitals: Abnormal Heart Rate (<60 or >100)
        risk_score += self.df["Heart Rate"].apply(lambda x: 1 if (x < 60 or x > 100) else 0)

        # 3. Vital Vitals: Abnormal Blood Pressure (Systolic >140 or Diastolic >90)
        def parse_bp_risk(bp_str):
            try:
                sys_dia = str(bp_str).split('/')
                sys = int(sys_dia[0])
                dia = int(sys_dia[1])
                return 1 if (sys >= 140 or dia >= 90) else 0
            except (ValueError, IndexError):
                return 0
                
        risk_score += self.df["Blood Pressure"].apply(parse_bp_risk)

        # 4. Obesity Risk (BMI >= 30)
        risk_score += self.df["BMI"].apply(lambda x: 1 if x >= 30.0 else 0)

        # 5. Senior Age Risk (Age >= 65)
        risk_score += self.df["Age"].apply(lambda x: 1 if x >= 65 else 0)

        # Map scores to categories
        self.df["Risk Score"] = risk_score
        
        risk_conditions = [
            (self.df["Risk Score"] <= 1),
            (self.df["Risk Score"] >= 2) & (self.df["Risk Score"] <= 3),
            (self.df["Risk Score"] >= 4) & (self.df["Risk Score"] <= 5),
            (self.df["Risk Score"] >= 6)
        ]
        risk_categories = ["Low Risk", "Moderate Risk", "High Risk", "Critical Risk"]
        self.df["Risk Category"] = np.select(risk_conditions, risk_categories, default="Low Risk")
        
        logger.info("Risk Categories computed successfully.")

    def run_feature_engineering(self) -> pd.DataFrame:
        """
        Execute all transformations.
        """
        if self.df is None:
            raise ValueError("No data loaded. Call load_data() first.")

        try:
            self.categorize_bmi()
            self.categorize_age()
            self.calculate_clinical_risk()
            return self.df
        except Exception as e:
            logger.error(f"Error executing feature engineering: {str(e)}", exc_info=True)
            raise

    def save_data(self) -> None:
        """
        Save the final analytical dataset.
        """
        try:
            logger.info(f"Saving final analytical dataset to: {self.output_path}")
            os.makedirs(os.path.dirname(self.output_path), exist_ok=True)
            self.df.to_csv(self.output_path, index=False)
            logger.info("Final dataset saved successfully.")
        except Exception as e:
            logger.error(f"Failed to save engineered dataset: {str(e)}", exc_info=True)
            raise

if __name__ == "__main__":
    # Test script locally when executed directly
    CLEANED_FILE = "c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset/cleaned_healthcare_admissions.csv"
    FINAL_FILE = "c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset/final_healthcare_admissions.csv"
    
    engineer = HealthcareFeatureEngineer(CLEANED_FILE, FINAL_FILE)
    engineer.load_data()
    engineer.run_feature_engineering()
    engineer.save_data()
