-- Healthcare Analytics Dashboard - 50 Interview-Level Analytical Queries
-- Dialect: Standard ANSI SQL (Compatible with PostgreSQL / Microsoft SQL Server)

-- ============================================================================
-- MODULE 1: GROUP BY & HAVING (QUERIES 1 - 8)
-- ============================================================================

-- Q1: Total admissions and total billing cost by clinical department.
SELECT 
    department, 
    COUNT(*) AS total_admissions, 
    SUM(medical_cost) AS total_revenue,
    ROUND(AVG(medical_cost), 2) AS avg_cost
FROM fact_admissions
GROUP BY department
ORDER BY total_revenue DESC;

-- Q2: Departments with average Length of Stay (LOS) greater than 5 days.
SELECT 
    department, 
    ROUND(AVG(length_of_stay), 2) AS avg_los,
    COUNT(*) AS patient_volume
FROM fact_admissions
GROUP BY department
HAVING AVG(length_of_stay) > 5
ORDER BY avg_los DESC;

-- Q3: Average billing cost by insurance payer, showing only payers with more than 1 admission.
SELECT 
    p.payer_name, 
    COUNT(f.admission_id) AS total_admissions,
    ROUND(AVG(f.medical_cost), 2) AS avg_billing
FROM fact_admissions f
JOIN dim_payers p ON f.payer_id = p.payer_id
GROUP BY p.payer_name
HAVING COUNT(f.admission_id) > 1
ORDER BY avg_billing DESC;

-- Q4: Total admissions count and average patient age by patient state.
SELECT 
    pat.state, 
    COUNT(f.admission_id) AS patient_count,
    ROUND(AVG(pat.age), 1) AS avg_age
FROM fact_admissions f
JOIN dim_patients pat ON f.patient_id = pat.patient_id
GROUP BY pat.state
ORDER BY patient_count DESC;

-- Q5: Count of admissions by month (Admissions Seasonality).
SELECT 
    DATE_TRUNC('month', admission_date) AS admission_month,
    COUNT(*) AS monthly_admissions,
    ROUND(SUM(medical_cost), 2) AS monthly_revenue
FROM fact_admissions
GROUP BY DATE_TRUNC('month', admission_date)
ORDER BY admission_month;

-- Q6: Number of cases where the outcome was 'Readmitted' grouped by Hospital.
SELECT 
    h.hospital_name,
    COUNT(f.admission_id) AS readmission_count
FROM fact_admissions f
JOIN dim_hospitals h ON f.hospital_id = h.hospital_id
WHERE f.outcome = 'Readmitted'
GROUP BY h.hospital_name
ORDER BY readmission_count DESC;

-- Q7: Diseases (Diagnoses) with at least 2 patient occurrences.
SELECT 
    diagnosis,
    COUNT(*) AS case_count,
    ROUND(AVG(medical_cost), 2) AS avg_treatment_cost
FROM fact_admissions
GROUP BY diagnosis
HAVING COUNT(*) >= 2
ORDER BY case_count DESC;

-- Q8: Attending doctors who have treated patients in more than 1 clinical department.
SELECT 
    d.doctor_name,
    COUNT(DISTINCT f.department) AS department_count
FROM fact_admissions f
JOIN dim_doctors d ON f.doctor_id = d.doctor_id
GROUP BY d.doctor_name
HAVING COUNT(DISTINCT f.department) > 1;


-- ============================================================================
-- MODULE 2: CASE & JOINS (QUERIES 9 - 16)
-- ============================================================================

-- Q9: Patient BMI classification into standard clinical cohorts.
SELECT 
    patient_id,
    age,
    bmi,
    CASE 
        WHEN bmi < 18.5 THEN 'Underweight'
        WHEN bmi >= 18.5 AND bmi < 25.0 THEN 'Normal'
        WHEN bmi >= 25.0 AND bmi < 30.0 THEN 'Overweight'
        ELSE 'Obese'
    END AS bmi_category
FROM dim_patients
ORDER BY bmi DESC;

-- Q10: Age Group classification and billing contribution.
SELECT 
    CASE 
        WHEN p.age < 18 THEN 'Pediatric'
        WHEN p.age >= 18 AND p.age < 65 THEN 'Adult'
        ELSE 'Senior'
    END AS age_group,
    COUNT(f.admission_id) AS admissions_count,
    SUM(f.medical_cost) AS total_cost
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY 
    CASE 
        WHEN p.age < 18 THEN 'Pediatric'
        WHEN p.age >= 18 AND p.age < 65 THEN 'Adult'
        ELSE 'Senior'
    END;

-- Q11: Complete patient billing overview displaying hospital, doctor, and department names.
SELECT 
    f.admission_id,
    p.patient_id,
    p.age,
    p.gender,
    h.hospital_name,
    d.doctor_name,
    f.department,
    f.diagnosis,
    f.medical_cost
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
JOIN dim_hospitals h ON f.hospital_id = h.hospital_id
JOIN dim_doctors d ON f.doctor_id = d.doctor_id;

-- Q12: Top 3 states by average medical cost of patients.
SELECT 
    p.state,
    ROUND(AVG(f.medical_cost), 2) AS avg_cost,
    SUM(f.medical_cost) AS total_cost
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.state
ORDER BY avg_cost DESC
LIMIT 3;

-- Q13: Average heart rate and BMI by patient blood group.
SELECT 
    p.blood_group,
    ROUND(AVG(f.heart_rate), 1) AS avg_heart_rate,
    ROUND(AVG(p.bmi), 1) AS avg_bmi,
    COUNT(*) AS patient_count
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.blood_group
ORDER BY avg_bmi DESC;

-- Q14: Clinical outcomes breakdown by patient gender.
SELECT 
    p.gender,
    f.outcome,
    COUNT(*) AS case_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY p.gender), 2) AS percentage_contribution
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.gender, f.outcome
ORDER BY p.gender, case_count DESC;

-- Q15: Cost comparisons between diabetic and non-diabetic patient cohorts.
SELECT 
    p.diabetes,
    COUNT(*) AS patient_count,
    ROUND(AVG(f.medical_cost), 2) AS avg_cost,
    ROUND(AVG(f.length_of_stay), 1) AS avg_los
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.diabetes;

-- Q16: Average cost for patients with hypertension by hospital.
SELECT 
    h.hospital_name,
    ROUND(AVG(CASE WHEN p.hypertension = 1 THEN f.medical_cost ELSE NULL END), 2) AS hypertensive_avg_cost,
    ROUND(AVG(CASE WHEN p.hypertension = 0 THEN f.medical_cost ELSE NULL END), 2) AS baseline_avg_cost
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
JOIN dim_hospitals h ON f.hospital_id = h.hospital_id
GROUP BY h.hospital_name;


-- ============================================================================
-- MODULE 3: COMMON TABLE EXPRESSIONS (CTEs) (QUERIES 17 - 24)
-- ============================================================================

-- Q17: CTE to identify patients who incurred costs exceeding their department's average.
WITH dept_avg AS (
    SELECT department, AVG(medical_cost) AS avg_dept_cost
    FROM fact_admissions
    GROUP BY department
)
SELECT f.patient_id, f.department, f.medical_cost, ROUND(d.avg_dept_cost, 2) AS dept_average
FROM fact_admissions f
JOIN dept_avg d ON f.department = d.department
WHERE f.medical_cost > d.avg_dept_cost;

-- Q18: CTE generating running totals of billing costs over time.
WITH monthly_billing AS (
    SELECT 
        DATE_TRUNC('month', admission_date) AS month,
        SUM(medical_cost) AS total_billing
    FROM fact_admissions
    GROUP BY DATE_TRUNC('month', admission_date)
)
SELECT 
    month, 
    ROUND(total_billing, 2) AS monthly_revenue,
    ROUND(SUM(total_billing) OVER (ORDER BY month), 2) AS running_total_revenue
FROM monthly_billing;

-- Q19: CTE to identify the most common diagnosis within each clinical department.
WITH diagnosis_counts AS (
    SELECT department, diagnosis, COUNT(*) AS cnt,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY COUNT(*) DESC) as rn
    FROM fact_admissions
    GROUP BY department, diagnosis
)
SELECT department, diagnosis, cnt AS case_count
FROM diagnosis_counts
WHERE rn = 1;

-- Q20: CTE identifying patients with multiple admissions.
WITH patient_visits AS (
    SELECT patient_id, COUNT(*) AS admission_count
    FROM fact_admissions
    GROUP BY patient_id
)
SELECT p.patient_id, p.age, p.gender, v.admission_count
FROM patient_visits v
JOIN dim_patients p ON v.patient_id = p.patient_id
WHERE v.admission_count > 1;

-- Q21: CTE ranking hospitals by total revenue.
WITH hospital_rev AS (
    SELECT hospital_id, SUM(medical_cost) AS total_revenue
    FROM fact_admissions
    GROUP BY hospital_id
)
SELECT h.hospital_name, ROUND(r.total_revenue, 2) AS revenue,
       RANK() OVER (ORDER BY r.total_revenue DESC) as revenue_rank
FROM hospital_rev r
JOIN dim_hospitals h ON r.hospital_id = h.hospital_id;

-- Q22: CTE targeting doctors who handled high or critical risk patients.
WITH risk_patients AS (
    SELECT admission_id, doctor_id, risk_category
    FROM fact_admissions
    WHERE risk_category IN ('High Risk', 'Critical Risk')
)
SELECT d.doctor_name, d.specialty, COUNT(rp.admission_id) AS critical_patient_count
FROM risk_patients rp
JOIN dim_doctors d ON rp.doctor_id = d.doctor_id
GROUP BY d.doctor_name, d.specialty
ORDER BY critical_patient_count DESC;

-- Q23: CTE comparing Average LOS of Seniors (65+) vs. younger cohorts.
WITH age_buckets AS (
    SELECT 
        f.length_of_stay,
        CASE WHEN p.age >= 65 THEN 'Senior' ELSE 'General' END AS demographic_tier
    FROM fact_admissions f
    JOIN dim_patients p ON f.patient_id = p.patient_id
)
SELECT 
    demographic_tier,
    ROUND(AVG(length_of_stay), 2) AS avg_los,
    COUNT(*) AS cohort_size
FROM age_buckets
GROUP BY demographic_tier;

-- Q24: CTE mapping disease case percentage and revenue contribution.
WITH total_metrics AS (
    SELECT SUM(medical_cost) AS net_cost, COUNT(*) AS net_cases FROM fact_admissions
),
disease_metrics AS (
    SELECT 
        diagnosis, 
        COUNT(*) AS cases,
        SUM(medical_cost) AS cost
    FROM fact_admissions
    GROUP BY diagnosis
)
SELECT 
    d.diagnosis,
    d.cases,
    ROUND(100.0 * d.cases / t.net_cases, 2) AS pct_of_cases,
    ROUND(d.cost, 2) AS total_billing,
    ROUND(100.0 * d.cost / t.net_cost, 2) AS pct_of_revenue
FROM disease_metrics d, total_metrics t
ORDER BY total_billing DESC;


-- ============================================================================
-- MODULE 4: WINDOW FUNCTIONS, PARTITIONING & RANKING (QUERIES 25 - 34)
-- ============================================================================

-- Q25: Rank patients within each department by medical billing costs.
SELECT 
    admission_id,
    department,
    patient_id,
    medical_cost,
    DENSE_RANK() OVER(PARTITION BY department ORDER BY medical_cost DESC) AS cost_rank
FROM fact_admissions;

-- Q26: Retrieve the previous patient's admission date in the department using LAG().
SELECT 
    admission_id,
    department,
    admission_date,
    LAG(admission_date) OVER(PARTITION BY department ORDER BY admission_date) AS prev_admission_date
FROM fact_admissions;

-- Q27: Retrieve the next patient's admission date in the department using LEAD().
SELECT 
    admission_id,
    department,
    admission_date,
    LEAD(admission_date) OVER(PARTITION BY department ORDER BY admission_date) AS next_admission_date
FROM fact_admissions;

-- Q28: Calculate the cumulative running average of Length of Stay (LOS) by department.
SELECT 
    admission_id,
    department,
    length_of_stay,
    ROUND(AVG(length_of_stay) OVER(
        PARTITION BY department 
        ORDER BY admission_date 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS running_avg_los
FROM fact_admissions;

-- Q29: Calculate percent rank of medical cost within clinical departments.
SELECT 
    admission_id,
    department,
    medical_cost,
    ROUND(PERCENT_RANK() OVER(PARTITION BY department ORDER BY medical_cost) * 100, 2) AS cost_percentile
FROM fact_admissions;

-- Q30: Segment patients into cost quartiles (NTILE) by department.
SELECT 
    admission_id,
    department,
    medical_cost,
    NTILE(4) OVER(PARTITION BY department ORDER BY medical_cost) AS cost_quartile
FROM fact_admissions;

-- Q31: Rank doctors within their specialized departments based on patient volume.
SELECT 
    specialty,
    doctor_name,
    patient_count,
    ROW_NUMBER() OVER(PARTITION BY specialty ORDER BY patient_count DESC) AS rank_in_specialty
FROM (
    SELECT d.specialty, d.doctor_name, COUNT(f.admission_id) AS patient_count
    FROM fact_admissions f
    JOIN dim_doctors d ON f.doctor_id = d.doctor_id
    GROUP BY d.specialty, d.doctor_name
) sub;

-- Q32: Identify patient readmission patterns using window functions.
SELECT 
    patient_id,
    admission_date,
    LAG(admission_date) OVER(PARTITION BY patient_id ORDER BY admission_date) AS last_discharge_date,
    admission_date - LAG(admission_date) OVER(PARTITION BY patient_id ORDER BY admission_date) AS days_between_visits
FROM fact_admissions;

-- Q33: 3-period moving average of medical costs.
SELECT 
    admission_id,
    admission_date,
    medical_cost,
    ROUND(AVG(medical_cost) OVER(
        ORDER BY admission_date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_cost
FROM fact_admissions;

-- Q34: Retrieve the first and last diagnosis of each patient across their visits.
SELECT DISTINCT
    patient_id,
    FIRST_VALUE(diagnosis) OVER(PARTITION BY patient_id ORDER BY admission_date) AS first_diagnosis,
    LAST_VALUE(diagnosis) OVER(
        PARTITION BY patient_id 
        ORDER BY admission_date 
        RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS latest_diagnosis
FROM fact_admissions;


-- ============================================================================
-- MODULE 5: ENTERPRISE PERFORMANCE & OUTLIERS (QUERIES 35 - 46)
-- ============================================================================

-- Q35: Top 3 hospitals based on patient intake volume.
SELECT 
    h.hospital_name,
    COUNT(f.admission_id) AS total_patients
FROM fact_admissions f
JOIN dim_hospitals h ON f.hospital_id = h.hospital_id
GROUP BY h.hospital_name
ORDER BY total_patients DESC
LIMIT 3;

-- Q36: Top 3 doctors generating the highest revenue.
SELECT 
    d.doctor_name,
    d.specialty,
    SUM(f.medical_cost) AS billing_generated
FROM fact_admissions f
JOIN dim_doctors d ON f.doctor_id = d.doctor_id
GROUP BY d.doctor_name, d.specialty
ORDER BY billing_generated DESC
LIMIT 3;

-- Q37: Average cost and average BMI by State.
SELECT 
    p.state,
    ROUND(AVG(f.medical_cost), 2) AS avg_cost,
    ROUND(AVG(p.bmi), 2) AS avg_bmi
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.state
ORDER BY avg_cost DESC;

-- Q38: Month-over-Month growth in patient admissions.
WITH monthly_volume AS (
    SELECT 
        DATE_TRUNC('month', admission_date) AS month,
        COUNT(*) AS count_admissions
    FROM fact_admissions
    GROUP BY DATE_TRUNC('month', admission_date)
)
SELECT 
    month,
    count_admissions,
    LAG(count_admissions) OVER(ORDER BY month) AS prev_month_admissions,
    ROUND(100.0 * (count_admissions - LAG(count_admissions) OVER(ORDER BY month)) / 
          LAG(count_admissions) OVER(ORDER BY month), 2) AS mom_pct_growth
FROM monthly_volume;

-- Q39: Outlier Detection: Finding patients with costs 2 Standard Deviations above the mean.
WITH stats AS (
    SELECT AVG(medical_cost) AS avg_c, STDDEV(medical_cost) AS std_c
    FROM fact_admissions
)
SELECT f.patient_id, f.medical_cost, ROUND(s.avg_c, 2) AS average, ROUND(s.std_c, 2) AS std_dev
FROM fact_admissions f, stats s
WHERE f.medical_cost > (s.avg_c + (2 * s.std_c));

-- Q40: Capacity Check: Identifying peak admission days.
SELECT 
    CAST(admission_date AS DATE) AS event_day,
    COUNT(*) AS admission_count
FROM fact_admissions
GROUP BY CAST(admission_date AS DATE)
ORDER BY admission_count DESC
LIMIT 5;

-- Q41: Average daily cost rate (cost per day of stay) by clinical department.
SELECT 
    department,
    ROUND(SUM(medical_cost) / SUM(CASE WHEN length_of_stay = 0 THEN 1 ELSE length_of_stay END), 2) AS cost_per_bed_day
FROM fact_admissions
GROUP BY department
ORDER BY cost_per_bed_day DESC;

-- Q42: Percentage of admissions resulting in readmission by primary diagnosis.
SELECT 
    diagnosis,
    COUNT(*) AS total_cases,
    SUM(CASE WHEN outcome = 'Readmitted' THEN 1 ELSE 0 END) AS readmission_cases,
    ROUND(100.0 * SUM(CASE WHEN outcome = 'Readmitted' THEN 1 ELSE 0 END) / COUNT(*), 2) AS readmission_rate
FROM fact_admissions
GROUP BY diagnosis
ORDER BY readmission_rate DESC;

-- Q43: Success and survival rates of expensive surgical treatments.
SELECT 
    treatment,
    COUNT(*) AS total_cases,
    SUM(CASE WHEN outcome IN ('Recovered', 'Improved') THEN 1 ELSE 0 END) AS success_cases,
    ROUND(100.0 * SUM(CASE WHEN outcome IN ('Recovered', 'Improved') THEN 1 ELSE 0 END) / COUNT(*), 2) AS success_rate
FROM fact_admissions
GROUP BY treatment
HAVING AVG(medical_cost) > 10000
ORDER BY success_rate DESC;

-- Q44: Senior patients classified as Critical Risk.
SELECT 
    p.patient_id,
    p.age,
    f.diagnosis,
    f.risk_category,
    d.doctor_name AS attending_physician
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
JOIN dim_doctors d ON f.doctor_id = d.doctor_id
WHERE p.age >= 65 AND f.risk_category = 'Critical Risk';

-- Q45: Physiological comparison (BMI, Heart Rate) for diabetic patient cohorts.
SELECT 
    p.diabetes,
    ROUND(AVG(p.bmi), 2) AS avg_bmi,
    ROUND(AVG(f.heart_rate), 1) AS avg_heart_rate,
    ROUND(AVG(f.length_of_stay), 2) AS avg_los
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.diabetes;

-- Q46: Medical cost distribution across blood groups.
SELECT 
    p.blood_group,
    ROUND(MIN(f.medical_cost), 2) AS min_cost,
    ROUND(AVG(f.medical_cost), 2) AS avg_cost,
    ROUND(MAX(f.medical_cost), 2) AS max_cost
FROM fact_admissions f
JOIN dim_patients p ON f.patient_id = p.patient_id
GROUP BY p.blood_group
ORDER BY avg_cost DESC;


-- ============================================================================
-- MODULE 6: VIEWS & STORED PROCEDURES (QUERIES 47 - 50)
-- ============================================================================

-- Q47: Create View for Hospital Performance Summary.
CREATE OR REPLACE VIEW v_hospital_performance_summary AS
SELECT 
    h.hospital_name,
    COUNT(f.admission_id) AS total_admissions,
    ROUND(AVG(f.length_of_stay), 2) AS avg_los,
    ROUND(SUM(f.medical_cost), 2) AS total_revenue,
    ROUND(AVG(f.medical_cost), 2) AS avg_billing_cost,
    SUM(CASE WHEN f.outcome = 'Readmitted' THEN 1 ELSE 0 END) AS total_readmissions
FROM fact_admissions f
JOIN dim_hospitals h ON f.hospital_id = h.hospital_id
GROUP BY h.hospital_name;

-- Test View
SELECT * FROM v_hospital_performance_summary;

-- Q48: Create View for Patient Clinical Risk Profiles.
CREATE OR REPLACE VIEW v_patient_risk_profile AS
SELECT 
    p.patient_id,
    p.age,
    p.gender,
    p.bmi,
    p.diabetes,
    p.hypertension,
    f.blood_pressure,
    f.heart_rate,
    f.risk_score,
    f.risk_category
FROM dim_patients p
JOIN fact_admissions f ON p.patient_id = f.patient_id;

-- Test View
SELECT * FROM v_patient_risk_profile WHERE risk_category = 'Critical Risk';

-- Q49: Stored Procedure to extract physician workload summary.
-- Syntax compatible with PostgreSQL. For SQL Server, use CREATE PROCEDURE [name] AS...
CREATE OR REPLACE PROCEDURE sp_get_doctor_summary(
    IN target_doctor_id INT,
    OUT doctor_name_out VARCHAR,
    OUT total_patients_out INT,
    OUT avg_los_out NUMERIC,
    OUT total_revenue_out NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT d.doctor_name INTO doctor_name_out
    FROM dim_doctors d
    WHERE d.doctor_id = target_doctor_id;

    SELECT 
        COUNT(*),
        ROUND(AVG(length_of_stay), 1),
        ROUND(SUM(medical_cost), 2)
    INTO 
        total_patients_out,
        avg_los_out,
        total_revenue_out
    FROM fact_admissions
    WHERE doctor_id = target_doctor_id;
END;
$$;

-- Q50: Stored Procedure to audit patient readmissions by facility.
CREATE OR REPLACE PROCEDURE sp_audit_facility_readmissions(
    IN target_hospital_id INT,
    OUT readmission_pct_out NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    total_cases INT;
    readmit_cases INT;
BEGIN
    SELECT COUNT(*) INTO total_cases
    FROM fact_admissions
    WHERE hospital_id = target_hospital_id;

    SELECT COUNT(*) INTO readmit_cases
    FROM fact_admissions
    WHERE hospital_id = target_hospital_id AND outcome = 'Readmitted';

    IF total_cases > 0 THEN
        readmission_pct_out := ROUND((100.0 * readmit_cases) / total_cases, 2);
    ELSE
        readmission_pct_out := 0.00;
    END IF;
END;
$$;
