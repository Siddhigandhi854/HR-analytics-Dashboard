"""
HR Analytics Dashboard - Exploratory Data Analysis (EDA)
Author: Senior Data Scientist
Date: July 2026

This script performs exploratory data analysis (EDA) on the cleaned HR Analytics dataset,
generates publication-ready visualizations, saves them to the 'images/' folder,
and prints key statistical findings.
"""

import os
import sys
import logging
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

# Configure Logging
logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] - %(message)s")
logger = logging.getLogger(__name__)

# Paths
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
WORKSPACE_DIR = os.path.dirname(SCRIPT_DIR)
DATA_PATH = os.path.join(WORKSPACE_DIR, "dataset", "cleaned_hr_data.csv")
IMAGES_DIR = os.path.join(WORKSPACE_DIR, "images")

# -------------------------------------------------------------------------
# Formatting Options (Corporate Slate & Coral/Teal Theme)
# -------------------------------------------------------------------------
sns.set_theme(style="whitegrid")
plt.rcParams.update({
    "figure.facecolor": "#FFFFFF",
    "axes.facecolor": "#FFFFFF",
    "font.family": "sans-serif",
    "font.sans-serif": ["Segoe UI", "Arial", "DejaVu Sans"],
    "font.size": 10,
    "axes.labelsize": 11,
    "axes.titlesize": 13,
    "xtick.labelsize": 9,
    "ytick.labelsize": 9,
    "figure.titlesize": 14
})

# Custom Corporate Palette
PRIMARY_COLOR = "#1E293B"  # Deep Slate Navy
ACCENT_BLUE = "#3B82F6"    # Ocean Blue
ACCENT_GREEN = "#10B981"   # Emerald Green
ACCENT_RED = "#EF4444"     # Coral Red
PALETTE = [PRIMARY_COLOR, ACCENT_BLUE, ACCENT_GREEN, ACCENT_RED]

# Create images folder if not exists
os.makedirs(IMAGES_DIR, exist_ok=True)

# -------------------------------------------------------------------------
# Load Data
# -------------------------------------------------------------------------
try:
    df = pd.read_csv(DATA_PATH)
    logger.info(f"Loaded dataset from {DATA_PATH}. Shape: {df.shape}")
except Exception as e:
    logger.error(f"Error loading dataset: {str(e)}")
    sys.exit(1)

# -------------------------------------------------------------------------
# 1. Employee Distribution by Job Role
# -------------------------------------------------------------------------
logger.info("Analyzing Employee Distribution by Job Role...")
plt.figure(figsize=(10, 5))
order = df["JobRole"].value_counts().index
sns.countplot(data=df, y="JobRole", order=order, color=PRIMARY_COLOR)
plt.title("Employee Count by Job Role", pad=15, weight="bold")
plt.xlabel("Employee Count")
plt.ylabel("Job Role")
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "employee_distribution.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 2. Department Analysis & Attrition
# -------------------------------------------------------------------------
logger.info("Analyzing Department Attrition Rates...")
plt.figure(figsize=(8, 5))
dept_attrition = df.groupby("Department")["AttritionFlag"].mean().reset_index()
dept_attrition["Attrition Rate (%)"] = dept_attrition["AttritionFlag"] * 100
sns.barplot(data=dept_attrition, x="Department", y="Attrition Rate (%)", palette=PALETTE)
plt.title("Attrition Rate by Department", pad=15, weight="bold")
plt.ylabel("Attrition Rate (%)")
plt.xlabel("Department")
plt.ylim(0, 30)
for index, row in dept_attrition.iterrows():
    plt.text(index, row["Attrition Rate (%)"] + 1, f"{row['Attrition Rate (%)']:.1f}%", 
             color="black", ha="center", weight="bold")
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "department_analysis.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 3. Salary Distribution
# -------------------------------------------------------------------------
logger.info("Analyzing Salary Distribution...")
plt.figure(figsize=(8, 5))
sns.histplot(data=df, x="MonthlyIncome", kde=True, color=ACCENT_BLUE, bins=30)
plt.axvline(df["MonthlyIncome"].median(), color=ACCENT_RED, linestyle="--", 
            label=f"Median Income: ${df['MonthlyIncome'].median():,.0f}")
plt.title("Monthly Income Distribution", pad=15, weight="bold")
plt.xlabel("Monthly Income ($)")
plt.ylabel("Count")
plt.legend()
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "salary_distribution.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 4. Age Distribution
# -------------------------------------------------------------------------
logger.info("Analyzing Age Distribution...")
plt.figure(figsize=(8, 5))
sns.histplot(data=df, x="Age", kde=True, color=ACCENT_GREEN, bins=25)
plt.axvline(df["Age"].mean(), color=PRIMARY_COLOR, linestyle="--", 
            label=f"Mean Age: {df['Age'].mean():.1f} Years")
plt.title("Employee Age Distribution", pad=15, weight="bold")
plt.xlabel("Age")
plt.ylabel("Count")
plt.legend()
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "age_distribution.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 5. Gender Distribution & Attrition
# -------------------------------------------------------------------------
logger.info("Analyzing Gender Distribution & Attrition...")
fig, axes = plt.subplots(1, 2, figsize=(12, 5))

# Donut Chart for Headcount
gender_counts = df["Gender"].value_counts()
axes[0].pie(gender_counts, labels=gender_counts.index, autopct="%1.1f%%", 
            startangle=90, colors=[ACCENT_BLUE, ACCENT_RED], pctdistance=0.85,
            textprops={"weight": "bold"})
centre_circle = plt.Circle((0,0), 0.70, fc="white")
axes[0].add_artist(centre_circle)
axes[0].set_title("Employee Headcount Share by Gender", pad=15, weight="bold")

# Bar Chart for Attrition Rate
gender_attrition = df.groupby("Gender")["AttritionFlag"].mean().reset_index()
gender_attrition["Attrition Rate (%)"] = gender_attrition["AttritionFlag"] * 100
sns.barplot(data=gender_attrition, x="Gender", y="Attrition Rate (%)", 
            palette=[ACCENT_BLUE, ACCENT_RED], ax=axes[1])
axes[1].set_title("Attrition Rate by Gender", pad=15, weight="bold")
axes[1].set_ylabel("Attrition Rate (%)")
axes[1].set_ylim(0, 25)
for index, row in gender_attrition.iterrows():
    axes[1].text(index, row["Attrition Rate (%)"] + 1, f"{row['Attrition Rate (%)']:.1f}%", 
                 color="black", ha="center", weight="bold")

plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "gender_distribution.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 6. Attrition Analysis (Overtime Breakdown)
# -------------------------------------------------------------------------
logger.info("Analyzing Attrition by Overtime Work...")
plt.figure(figsize=(8, 5))
ot_attrition = df.groupby("OverTime")["AttritionFlag"].mean().reset_index()
ot_attrition["Attrition Rate (%)"] = ot_attrition["AttritionFlag"] * 100
sns.barplot(data=ot_attrition, x="OverTime", y="Attrition Rate (%)", palette=[ACCENT_BLUE, ACCENT_RED])
plt.title("Attrition Rate: Overtime Workers vs. Non-Overtime", pad=15, weight="bold")
plt.ylabel("Attrition Rate (%)")
plt.xlabel("Works Overtime")
plt.ylim(0, 45)
for index, row in ot_attrition.iterrows():
    plt.text(index, row["Attrition Rate (%)"] + 1, f"{row['Attrition Rate (%)']:.1f}%", 
             color="black", ha="center", weight="bold")
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "attrition_analysis.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 7. Correlation Heatmap
# -------------------------------------------------------------------------
logger.info("Generating Correlation Heatmap...")
plt.figure(figsize=(10, 8))
numeric_cols = df.select_dtypes(include=[np.number]).columns
# Exclude raw ID columns and constant parameters
cols_to_corr = [col for col in numeric_cols if col not in ["EmployeeNumber", "EmployeeCount", "StandardHours"]]
corr_matrix = df[cols_to_corr].corr()
sns.heatmap(corr_matrix, annot=False, cmap="coolwarm", fmt=".2f", linewidths=0.5, vmin=-1, vmax=1)
plt.title("Correlation Matrix of Numeric Variables", pad=15, weight="bold")
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "correlation_heatmap.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 8. Outlier Detection in Monthly Income
# -------------------------------------------------------------------------
logger.info("Detecting Compensation Outliers...")
plt.figure(figsize=(12, 6))
sns.boxplot(data=df, x="MonthlyIncome", y="JobRole", palette="muted")
plt.title("Monthly Income Distribution by Job Role (Outlier Detection)", pad=15, weight="bold")
plt.xlabel("Monthly Income ($)")
plt.ylabel("Job Role")
plt.tight_layout()
plt.savefig(os.path.join(IMAGES_DIR, "outlier_detection.png"), dpi=150)
plt.close()

# -------------------------------------------------------------------------
# 9. Feature Importance via Random Forest
# -------------------------------------------------------------------------
logger.info("Computing Feature Importance using Random Forest...")
try:
    from sklearn.ensemble import RandomForestClassifier
    from sklearn.preprocessing import LabelEncoder

    # Prepare features
    features_df = df.copy()
    
    # Select feature columns to evaluate
    eval_cols = [
        "Age", "DistanceFromHome", "Education", "EnvironmentSatisfaction", 
        "JobSatisfaction", "MonthlyIncome", "PerformanceRating", "RelationshipSatisfaction", 
        "TotalWorkingYears", "TrainingTimesLastYear", "WorkLifeBalance", 
        "YearsAtCompany", "BusinessTravel", "Department", "Gender", 
        "JobRole", "MaritalStatus", "OverTime"
    ]
    
    X = features_df[eval_cols].copy()
    y = features_df["AttritionFlag"]
    
    # Label encode categorical columns
    categorical_cols = X.select_dtypes(include=["object"]).columns
    for col in categorical_cols:
        le = LabelEncoder()
        X[col] = le.fit_transform(X[col].astype(str))
        
    # Fit Random Forest
    rf = RandomForestClassifier(n_estimators=100, random_state=42)
    rf.fit(X, y)
    
    # Plot Importances
    importances = rf.feature_importances_
    indices = np.argsort(importances)[::-1]
    top_n = 10
    
    plt.figure(figsize=(10, 5))
    sns.barplot(x=importances[indices[:top_n]], y=np.array(eval_cols)[indices[:top_n]], color=ACCENT_BLUE)
    plt.title("Top 10 Drivers of Attrition (Random Forest Feature Importance)", pad=15, weight="bold")
    plt.xlabel("Relative Importance Score")
    plt.ylabel("Driver / Feature")
    plt.tight_layout()
    plt.savefig(os.path.join(IMAGES_DIR, "feature_importance.png"), dpi=150)
    plt.close()
    
    # Print top features to stdout
    print("\n[TOP DRIVERS OF ATTRITION]")
    for i in range(top_n):
        print(f"{i+1}. {eval_cols[indices[i]]}: {importances[indices[i]]*100:.2f}%")
        
except ImportError:
    logger.warning("Scikit-learn is not installed. Skipping ML-based feature importance mapping.")
    # Fallback back to correlation mapping
    print("\n[TOP DRIVERS OF ATTRITION (Correlation Fallback)]")
    attrition_corr = corr_matrix["AttritionFlag"].abs().sort_values(ascending=False)
    for i, (col, val) in enumerate(attrition_corr.iloc[1:11].items()):
         print(f"{i+1}. {col}: (Correlation: {val:.3f})")

# -------------------------------------------------------------------------
# Summary Statistical Findings
# -------------------------------------------------------------------------
total_employees = len(df)
terminated_employees = df["AttritionFlag"].sum()
overall_attrition = (terminated_employees / total_employees) * 100

print("\n==================================================")
print("EXECUTIVE SUMMARY STATISTICAL FINDINGS")
print("==================================================")
print(f"Total Headcount        : {total_employees}")
print(f"Total Attrition        : {terminated_employees}")
print(f"Overall Attrition Rate : {overall_attrition:.2f}%")
print("--------------------------------------------------")
print("Department Breakdown:")
for i, row in dept_attrition.iterrows():
    print(f" - {row['Department']}: {row['Attrition Rate (%)']:.1f}% Attrition")
print("--------------------------------------------------")
print("Overtime Breakdown:")
for i, row in ot_attrition.iterrows():
    print(f" - Overtime = {row['OverTime']}: {row['Attrition Rate (%)']:.1f}% Attrition")
print("==================================================")
