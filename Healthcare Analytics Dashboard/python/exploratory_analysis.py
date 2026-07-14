"""
Healthcare Analytics Dashboard - Exploratory Data Analysis (EDA)
Author: Senior Healthcare Data Scientist
Description: Analyzes clinical, operational, and financial patient records.
             Generates professional-grade charts and saves them inside the images/ folder.
"""

import os
import logging
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger("HealthcareETL.EDA")

# Set visualization style for professional reports
plt.style.use('seaborn-v0_8-whitegrid' if 'seaborn-v0_8-whitegrid' in plt.style.available else 'default')
sns.set_palette("muted")
sns.set_context("talk", font_scale=0.8)

class HealthcareEDA:
    def __init__(self, data_path: str, output_img_dir: str):
        """
        Initialize EDA with paths for input dataset and output directory for charts.
        """
        self.data_path = data_path
        self.output_img_dir = output_img_dir
        self.df = None
        os.makedirs(self.output_img_dir, exist_ok=True)

    def load_data(self):
        """
        Load the final analytical dataset.
        """
        logger.info(f"Loading dataset for EDA from: {self.data_path}")
        self.df = pd.read_csv(self.data_path)
        logger.info(f"Dataset successfully loaded. Shape: {self.df.shape}")

    def analyze_demographics(self):
        """
        Plot and save Age and Gender distributions.
        """
        logger.info("Analyzing Demographics...")
        fig, axes = plt.subplots(1, 2, figsize=(16, 7))

        # Age Distribution
        sns.histplot(data=self.df, x="Age", kde=True, ax=axes[0], color="#2b5c8f", bins=20)
        axes[0].set_title("Patient Age Distribution", fontsize=16, fontweight='bold', pad=15)
        axes[0].set_xlabel("Age", fontsize=12)
        axes[0].set_ylabel("Patient Count", fontsize=12)

        # Gender Distribution
        gender_counts = self.df["Gender"].value_counts()
        axes[1].pie(gender_counts, labels=gender_counts.index, autopct='%1.1f%%', 
                    startangle=90, colors=["#4682b4", "#f08080"], 
                    textprops={'fontsize': 12, 'weight': 'bold'},
                    wedgeprops={'edgecolor': 'w', 'linewidth': 2})
        axes[1].set_title("Patient Gender Breakdown", fontsize=16, fontweight='bold', pad=15)

        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "01_patient_demographics.png"), dpi=150)
        plt.close(fig)
        logger.info("Saved demographics chart.")

    def analyze_departments_and_diseases(self):
        """
        Plot patient volume by clinical department and diagnosis prevalence.
        """
        logger.info("Analyzing Departments and Disease distributions...")
        
        # Department Volume
        fig, ax = plt.subplots(figsize=(10, 6))
        sns.countplot(data=self.df, y="Department", order=self.df["Department"].value_counts().index, 
                      palette="viridis", ax=ax)
        ax.set_title("Patient Volume by Clinical Department", fontsize=16, fontweight='bold', pad=15)
        ax.set_xlabel("Admissions Count", fontsize=12)
        ax.set_ylabel("Department", fontsize=12)
        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "02_department_volume.png"), dpi=150)
        plt.close(fig)

        # Disease Prevalence
        fig, ax = plt.subplots(figsize=(12, 7))
        sns.countplot(data=self.df, y="Diagnosis", order=self.df["Diagnosis"].value_counts().index, 
                      palette="rocket", ax=ax)
        ax.set_title("Diagnosis Prevalence & Patient Distribution", fontsize=16, fontweight='bold', pad=15)
        ax.set_xlabel("Case Volume", fontsize=12)
        ax.set_ylabel("Primary Diagnosis", fontsize=12)
        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "03_disease_distribution.png"), dpi=150)
        plt.close(fig)
        logger.info("Saved department and disease distribution charts.")

    def analyze_hospital_performance(self):
        """
        Plot Average Length of Stay (LOS) and Cost by Hospital.
        """
        logger.info("Analyzing Hospital Performance...")
        fig, axes = plt.subplots(2, 1, figsize=(14, 12))

        # Avg LOS by Hospital
        avg_los = self.df.groupby("Hospital")["Length of Stay"].mean().reset_index().sort_values("Length of Stay")
        sns.barplot(data=avg_los, x="Length of Stay", y="Hospital", palette="Blues_d", ax=axes[0])
        axes[0].set_title("Average Patient Length of Stay (LOS) by Facility", fontsize=16, fontweight='bold', pad=15)
        axes[0].set_xlabel("Average Days", fontsize=12)
        axes[0].set_ylabel("Hospital", fontsize=12)

        # Avg Cost by Hospital
        avg_cost = self.df.groupby("Hospital")["Medical Cost"].mean().reset_index().sort_values("Medical Cost")
        sns.barplot(data=avg_cost, x="Medical Cost", y="Hospital", palette="Greens_d", ax=axes[1])
        axes[1].set_title("Average Medical Billed Cost by Facility", fontsize=16, fontweight='bold', pad=15)
        axes[1].set_xlabel("Average Cost ($)", fontsize=12)
        axes[1].set_ylabel("Hospital", fontsize=12)

        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "04_hospital_performance.png"), dpi=150)
        plt.close(fig)
        logger.info("Saved hospital performance chart.")

    def analyze_los_and_cost_drivers(self):
        """
        Plot Length of Stay and Medical Costs by Diagnosis.
        """
        logger.info("Analyzing LOS and Cost drivers...")
        
        # Length of Stay boxplot by Diagnosis
        fig, ax = plt.subplots(figsize=(14, 8))
        sns.boxplot(data=self.df, x="Length of Stay", y="Diagnosis", palette="Set2", ax=ax)
        ax.set_title("Length of Stay (LOS) Distribution by Diagnosis Type", fontsize=16, fontweight='bold', pad=15)
        ax.set_xlabel("Length of Stay (Days)", fontsize=12)
        ax.set_ylabel("Diagnosis", fontsize=12)
        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "05_los_by_diagnosis.png"), dpi=150)
        plt.close(fig)

        # Cost boxplot by Diagnosis
        fig, ax = plt.subplots(figsize=(14, 8))
        sns.boxplot(data=self.df, x="Medical Cost", y="Diagnosis", palette="Set3", ax=ax)
        ax.set_title("Medical Cost Distribution by Diagnosis Type", fontsize=16, fontweight='bold', pad=15)
        ax.set_xlabel("Medical Billed Cost ($)", fontsize=12)
        ax.set_ylabel("Diagnosis", fontsize=12)
        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "06_cost_by_diagnosis.png"), dpi=150)
        plt.close(fig)
        logger.info("Saved LOS and cost driver charts.")

    def analyze_insurance_and_financials(self):
        """
        Plot financial metrics by Insurance Provider.
        """
        logger.info("Analyzing Insurance and Financial profiles...")
        fig, axes = plt.subplots(1, 2, figsize=(18, 8))

        # Billed Cost Distribution by Insurance
        sns.boxplot(data=self.df, x="Insurance", y="Medical Cost", palette="pastel", ax=axes[0])
        axes[0].set_title("Medical Costs by Insurance Payer", fontsize=16, fontweight='bold', pad=15)
        axes[0].set_xlabel("Insurance Provider", fontsize=12)
        axes[0].set_ylabel("Medical Billed Cost ($)", fontsize=12)
        axes[0].tick_params(axis='x', rotation=30)

        # Average Length of Stay by Payer Group
        sns.barplot(data=self.df, x="Insurance", y="Length of Stay", palette="pastel", ax=axes[1], errorbar=None)
        axes[1].set_title("Average Length of Stay by Insurance Payer", fontsize=16, fontweight='bold', pad=15)
        axes[1].set_xlabel("Insurance Provider", fontsize=12)
        axes[1].set_ylabel("Length of Stay (Days)", fontsize=12)
        axes[1].tick_params(axis='x', rotation=30)

        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "07_insurance_analysis.png"), dpi=150)
        plt.close(fig)
        logger.info("Saved insurance financial chart.")

    def analyze_correlations(self):
        """
        Plot correlation matrix of physiological, operational, and financial indicators.
        """
        logger.info("Analyzing Correlation Heatmap...")
        fig, ax = plt.subplots(figsize=(10, 8))
        
        # Select numeric fields
        numeric_cols = [
            "Age", "Length of Stay", "Medical Cost", "BMI", 
            "Heart Rate", "Diabetes", "Hypertension", "Risk Score"
        ]
        corr_matrix = self.df[numeric_cols].corr()

        sns.heatmap(corr_matrix, annot=True, cmap="coolwarm", fmt=".2f", linewidths=0.5, 
                    cbar_kws={"shrink": 0.8}, annot_kws={"size": 11, "weight": "bold"}, ax=ax)
        
        ax.set_title("Physiological, Operational, & Financial Correlation Matrix", 
                     fontsize=16, fontweight='bold', pad=20)
        plt.xticks(rotation=45, ha='right')
        plt.yticks(rotation=0)
        plt.tight_layout()
        fig.savefig(os.path.join(self.output_img_dir, "08_correlation_heatmap.png"), dpi=150)
        plt.close(fig)
        logger.info("Saved correlation heatmap.")

    def run_all_eda(self):
        """
        Run all analysis scripts sequentially.
        """
        self.load_data()
        self.analyze_demographics()
        self.analyze_departments_and_diseases()
        self.analyze_hospital_performance()
        self.analyze_los_and_cost_drivers()
        self.analyze_insurance_and_financials()
        self.analyze_correlations()
        logger.info("EDA completed successfully. All charts saved.")

if __name__ == "__main__":
    DATA_PATH = "c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset/final_healthcare_admissions.csv"
    OUTPUT_DIR = "c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/images"
    
    eda = HealthcareEDA(DATA_PATH, OUTPUT_DIR)
    eda.run_all_eda()
