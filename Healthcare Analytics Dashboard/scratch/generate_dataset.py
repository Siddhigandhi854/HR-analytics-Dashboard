import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import os

# Set seed for reproducibility
np.random.seed(42)

num_records = 10000

# Generating Patient IDs
patient_ids = [f"PAT{i:05d}" for i in range(1, num_records + 1)]

# Demographics
ages = np.random.choice(
    [np.random.randint(1, 18), np.random.randint(18, 50), np.random.randint(50, 75), np.random.randint(75, 95)],
    size=num_records,
    p=[0.05, 0.35, 0.40, 0.20]
)

genders = np.random.choice(["Male", "Female"], size=num_records, p=[0.48, 0.52])

# Geographics
locations = [
    ("New York", "NY"), ("Los Angeles", "CA"), ("Chicago", "IL"), ("Houston", "TX"),
    ("Phoenix", "AZ"), ("Philadelphia", "PA"), ("San Antonio", "TX"), ("San Diego", "CA"),
    ("Dallas", "TX"), ("San Jose", "CA"), ("Austin", "TX"), ("Jacksonville", "FL"),
    ("San Francisco", "CA"), ("Indianapolis", "IN"), ("Columbus", "OH"), ("Fort Worth", "TX"),
    ("Charlotte", "NC"), ("Seattle", "WA"), ("Denver", "CO"), ("El Paso", "TX")
]
chosen_locs = [locations[np.random.randint(0, len(locations))] for _ in range(num_records)]
cities = [loc[0] for loc in chosen_locs]
states = [loc[1] for loc in chosen_locs]

blood_groups = np.random.choice(["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"], size=num_records, p=[0.35, 0.07, 0.09, 0.02, 0.38, 0.06, 0.02, 0.01])

# BMI, Heart Rate (correlated with age/health)
bmis = []
heart_rates = []
for age in ages:
    if age < 18:
        bmis.append(round(np.random.uniform(15.0, 25.0), 1))
        heart_rates.append(np.random.randint(70, 110))
    elif age > 60:
        bmis.append(round(np.random.uniform(22.0, 42.0), 1))
        heart_rates.append(np.random.randint(60, 95))
    else:
        bmis.append(round(np.random.uniform(18.5, 38.0), 1))
        heart_rates.append(np.random.randint(60, 100))

# Diabetes and Hypertension correlated with BMI and Age
diabetes_list = []
hypertension_list = []
blood_pressures = []

for i in range(num_records):
    age = ages[i]
    bmi = bmis[i]
    
    # Probabilities
    diab_prob = 0.05
    hyper_prob = 0.08
    
    if bmi > 30:
        diab_prob += 0.20
        hyper_prob += 0.25
    if age > 50:
        diab_prob += 0.15
        hyper_prob += 0.25
        
    diab_prob = min(diab_prob, 0.85)
    hyper_prob = min(hyper_prob, 0.90)
    
    has_diab = 1 if np.random.random() < diab_prob else 0
    has_hyper = 1 if np.random.random() < hyper_prob else 0
    
    diabetes_list.append(has_diab)
    hypertension_list.append(has_hyper)
    
    # Blood Pressure generation based on Hypertension
    if has_hyper:
        systolic = np.random.randint(130, 175)
        diastolic = np.random.randint(85, 105)
    else:
        systolic = np.random.randint(110, 129)
        diastolic = np.random.randint(70, 84)
    blood_pressures.append(f"{systolic}/{diastolic}")

# Operations & Facilities
hospitals = ["Saint Luke Medical Center", "Green Valley Hospital", "Metro Health General", "St. Jude Research Hospital", "Apex Memorial Health"]
doctors = [
    "Dr. Sarah Jenkins", "Dr. David Patel", "Dr. Emily Wong", "Dr. Marcus Vance", "Dr. Helen Rostova",
    "Dr. Alan Grant", "Dr. Robert Chen", "Dr. Chloe Mercer", "Dr. James Carter", "Dr. Linda Hamilton"
]
departments = ["Cardiology", "Neurology", "Pediatrics", "Emergency", "General Medicine", "Oncology", "Orthopedics"]

chosen_hospitals = np.random.choice(hospitals, size=num_records)
chosen_doctors = np.random.choice(doctors, size=num_records)
chosen_departments = np.random.choice(departments, size=num_records)

# Diagnosis and Treatment mapping
diag_treat_map = {
    "Cardiology": [
        ("Myocardial Infarction", "Angioplasty & Stent Placement"),
        ("Atrial Fibrillation", "Beta-Blocker Therapy & Ablation"),
        ("Heart Failure", "ACE Inhibitors & Pacemaker Adjustment")
    ],
    "Neurology": [
        ("Ischemic Stroke", "Thrombolytic Therapy (tPA)"),
        ("Migraine", "Prophylactic Medication & IV Infusion"),
        ("Epilepsy", "Anticonvulsant Therapy Evaluation")
    ],
    "Pediatrics": [
        ("Bronchitis", "Nebulizer Therapy"),
        ("Acute Tonsillitis", "Antibiotic Regimen"),
        ("Asthma Exacerbation", "Corticosteroids & Oxygen Therapy")
    ],
    "Emergency": [
        ("Trauma / Fracture", "Reduction & Splinting"),
        ("Acute Appendicitis", "Emergency Appendectomy"),
        ("Dehydration", "Intravenous Hydration & Monitoring")
    ],
    "General Medicine": [
        ("Pneumonia", "Intravenous Antibiotics"),
        ("Urinary Tract Infection", "Oral Antibiotic Course"),
        ("Gastroenteritis", "Fluid Replacement Therapy")
    ],
    "Oncology": [
        ("Neoplasm / Tumor", "Chemotherapy Infusion"),
        ("Leukemia", "Bone Marrow Biopsy & Targeted Therapy"),
        ("Breast Cancer", "Radiation Therapy Planning")
    ],
    "Orthopedics": [
        ("Osteoarthritis", "Joint Infiltration Therapy"),
        ("Rotator Cuff Tear", "Physical Therapy & Arthroscopy"),
        ("Herniated Disc", "Epidural Steroid Injection")
    ]
}

diagnoses = []
treatments = []
for dept in chosen_departments:
    options = diag_treat_map[dept]
    chosen = options[np.random.randint(0, len(options))]
    diagnoses.append(chosen[0])
    treatments.append(chosen[1])

# Dates (Admission and Discharge)
start_date = datetime(2023, 1, 1)
admission_dates = []
discharge_dates = []
lengths_of_stay = []

for i in range(num_records):
    # Admission
    random_days = np.random.randint(0, 365 * 3) # 3 years span
    random_seconds = np.random.randint(0, 86400)
    admit_dt = start_date + timedelta(days=random_days, seconds=random_seconds)
    admission_dates.append(admit_dt.strftime("%Y-%m-%d %H:%M:%S"))
    
    # Length of Stay based on Department / Severity
    dept = chosen_departments[i]
    if dept in ["Cardiology", "Neurology", "Oncology"]:
        los = np.random.choice([np.random.randint(3, 7), np.random.randint(7, 15), np.random.randint(15, 25)], p=[0.5, 0.4, 0.1])
    elif dept in ["Emergency", "Pediatrics"]:
        los = np.random.choice([np.random.randint(1, 3), np.random.randint(3, 6)], p=[0.8, 0.2])
    else:
        los = np.random.randint(2, 10)
        
    lengths_of_stay.append(int(los))
    
    # Discharge
    discharge_dt = admit_dt + timedelta(days=int(los))
    discharge_dates.append(discharge_dt.strftime("%Y-%m-%d %H:%M:%S"))

# Medical Cost (based on department, treatment complexity, length of stay)
medical_costs = []
for i in range(num_records):
    dept = chosen_departments[i]
    los = lengths_of_stay[i]
    
    base_cost = {
        "Cardiology": 12000,
        "Neurology": 15000,
        "Pediatrics": 3000,
        "Emergency": 5000,
        "General Medicine": 4000,
        "Oncology": 25000,
        "Orthopedics": 9000
    }[dept]
    
    daily_rate = 1200
    complexity_multiplier = np.random.uniform(0.8, 1.4)
    cost = (base_cost + (los * daily_rate)) * complexity_multiplier
    medical_costs.append(round(cost, 2))

insurances = np.random.choice(["Medicare", "Medicaid", "Blue Cross", "Aetna", "UnitedHealthcare", "Self-Pay"], size=num_records, p=[0.25, 0.15, 0.25, 0.15, 0.15, 0.05])

# Outcomes
outcomes = np.random.choice(["Recovered", "Improved", "Readmitted", "Deceased"], size=num_records, p=[0.55, 0.30, 0.12, 0.03])

# Construct DataFrame
df = pd.DataFrame({
    "Patient ID": patient_ids,
    "Age": ages,
    "Gender": genders,
    "Hospital": chosen_hospitals,
    "Doctor": chosen_doctors,
    "Department": chosen_departments,
    "Diagnosis": diagnoses,
    "Treatment": treatments,
    "Admission Date": admission_dates,
    "Discharge Date": discharge_dates,
    "Length of Stay": lengths_of_stay,
    "Medical Cost": medical_costs,
    "Insurance": insurances,
    "City": cities,
    "State": states,
    "Blood Group": blood_groups,
    "BMI": bmis,
    "Heart Rate": heart_rates,
    "Blood Pressure": blood_pressures,
    "Diabetes": diabetes_list,
    "Hypertension": hypertension_list,
    "Outcome": outcomes
})

# Save to dataset folder
os.makedirs("c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset", exist_ok=True)
df.to_csv("c:/Users/siddh/OneDrive/Desktop/HR Analytics Dashboard (Power BI)/Healthcare Analytics Dashboard/dataset/healthcare_admissions.csv", index=False)
print("Dataset created successfully at dataset/healthcare_admissions.csv")
