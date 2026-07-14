# Fortune 500 Healthcare Dashboard Development Guide
**Author**: Microsoft Certified Power BI Developer & Senior Solutions Architect
**Status**: Ready for Production

---

## 1. Data Connection & Star Schema Modeling

To achieve optimal performance in Power BI (especially when querying millions of patient rows), we structure our data model as a **Star Schema** rather than linking raw flat files.

### The Star Schema Layout
```text
           [dim_patients] 
                 | (1:N)
                 |
[dim_hospitals]--+--[fact_admissions]--[dim_payers]
                 | (1:N)         | (1:N)
                 |               |
                 | (1:N)         | (1:N)
           [dim_doctors]     [dim_calendar]
```

### Model Configuration Steps:
1.  Establish relationships from dimension tables to the fact table.
2.  Set all cross-filter directions to **Single** (Dimension filters Fact table).
3.  Hide all foreign key columns in `fact_admissions` from the report view to ensure clean self-service analytics.
4.  Mark `dim_calendar` as the official Date Table.

---

## 2. Power Query (M Code) Transformations

Open the Power Query Editor (`Transform Data`) and ensure your data types and headers are set correctly. Use the following M Code script inside the **Advanced Editor** if connecting directly to the database or flat CSV:

```powerquery
let
    // Load Cleaned Dataset Source
    Source = Csv.Document(File.Contents("C:\Users\siddh\OneDrive\Desktop\HR Analytics Dashboard (Power BI)\Healthcare Analytics Dashboard\dataset\final_healthcare_admissions.csv"),[Delimiter=",", Columns=26, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    
    // Promote Headers
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    
    // Explicit Type Conversions to prevent runtime casting overhead
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{
        {"Patient ID", type text},
        {"Age", Int64.Type},
        {"Gender", type text},
        {"Hospital", type text},
        {"Doctor", type text},
        {"Department", type text},
        {"Diagnosis", type text},
        {"Treatment", type text},
        {"Admission Date", type datetime},
        {"Discharge Date", type datetime},
        {"Length of Stay", Int64.Type},
        {"Medical Cost", type number},
        {"Insurance", type text},
        {"City", type text},
        {"State", type text},
        {"Blood Group", type text},
        {"BMI", type number},
        {"Heart Rate", Int64.Type},
        {"Blood Pressure", type text},
        {"Diabetes", Int64.Type},
        {"Hypertension", Int64.Type},
        {"Outcome", type text},
        {"BMI Category", type text},
        {"Age Group", type text},
        {"Risk Score", Int64.Type},
        {"Risk Category", type text}
    }),
    
    // Replace nulls/empty fields in categorical variables
    #"Replaced Values" = Table.ReplaceValue(#"Changed Type","",null,Replacer.ReplaceValue,{"Outcome", "Insurance", "Treatment"})
in
    #"Replaced Values"
```

---

## 3. DAX Measures Dictionary

To implement high-speed calculations, create a dedicated table named `_Measures` and implement the following DAX calculations:

### Operational KPI Measures
```dax
Total Patients = DISTINCTCOUNT(fact_admissions[patient_id])
```
*   *Description*: Total unique patients treated.

```dax
Total Admissions = COUNT(fact_admissions[admission_id])
```
*   *Description*: Total hospital admission transactions.

```dax
Total Discharges = CALCULATE(
    COUNT(fact_admissions[admission_id]),
    NOT(ISBLANK(fact_admissions[discharge_date]))
)
```
*   *Description*: Count of patients safely discharged.

```dax
Average Length of Stay (Days) = AVERAGE(fact_admissions[length_of_stay])
```
*   *Description*: Median and average time a bed is occupied.

### Clinical & Quality KPI Measures
```dax
Readmission Rate % = 
VAR Total_Adm = [Total Admissions]
VAR Readmitted_Count = CALCULATE(
    COUNT(fact_admissions[admission_id]),
    fact_admissions[outcome] = "Readmitted"
)
RETURN
    DIVIDE(Readmitted_Count, Total_Adm, 0)
```
*   *Format*: Percentage (`0.0%`)

```dax
Mortality Rate % = 
VAR Total_Adm = [Total Admissions]
VAR Deceased_Count = CALCULATE(
    COUNT(fact_admissions[admission_id]),
    fact_admissions[outcome] = "Deceased"
)
RETURN
    DIVIDE(Deceased_Count, Total_Adm, 0)
```
*   *Format*: Percentage (`0.0%`)

```dax
Critical Patient Ratio = 
DIVIDE(
    CALCULATE([Total Admissions], fact_admissions[risk_category] = "Critical Risk"),
    [Total Admissions],
    0
)
```
*   *Format*: Percentage (`0.0%`)

### Financial KPI Measures
```dax
Total Billed Revenue = SUM(fact_admissions[medical_cost])
```
*   *Format*: Currency (`$#,##0`)

```dax
Average Treatment Cost = AVERAGE(fact_admissions[medical_cost])
```
*   *Format*: Currency (`$#,##0`)

```dax
Revenue per Bed Day = 
DIVIDE(
    [Total Billed Revenue],
    SUM(fact_admissions[length_of_stay]),
    0
)
```
*   *Format*: Currency (`$#,##0`)

---

## 4. UI Grid & Layout Wireframe

A professional dashboard uses an organized layout. Avoid chaotic placement and follow this 1920x1080 canvas standard:

```text
========================================================================================
[ HEADER BAR: Healthcare System Command Center | LOGO | LAST RUN TIMESTAMP ]
========================================================================================
[ FILTERS: Date Range Slider | Facility Selection | Department | Risk Classification ]
========================================================================================
[ KPI CARD 1 ]      [ KPI CARD 2 ]     [ KPI CARD 3 ]     [ KPI CARD 4 ]    [ KPI CARD 5 ]
Total Admissions    Total Patients     Avg Length of Stay  Total Revenue     Readmit Rate %
    10,000              10,000             7.5 Days           $185M             12.0%
========================================================================================
[ VISUAL ROW 1: Operations & Capacity ]
* Left: Department Case Volume (Clustered Bar Chart)
* Right: Length of Stay (LOS) by Diagnosis & Age Group (Matrix with heat conditional formatting)
========================================================================================
[ VISUAL ROW 2: Financials & Clinical Risk ]
* Left: Medical Cost vs. Insurance Payer (Stacked Column Chart)
* Right: Risk Category vs. Mortality & Readmission Rates (Scatter Plot/Bubble Chart)
========================================================================================
```

### Visual Enhancements:
*   Import the [custom_theme.json](file:///c:/Users/siddh/OneDrive/Desktop/HR%20Analytics%20Dashboard%20%28Power%20BI%29/Healthcare%20Analytics%20Dashboard/powerbi/custom_theme.json) file via the `View` tab -> `Browse for Themes`.
*   Add **Shadow Effects** (light grey, offset bottom-right) to all charts to make them pop off the page.
*   Configure tooltip pages to show patient vital summaries on hover.

---

## 5. Technical Interview Questions & Answers

If you are interviewing at top consulting firms (Deloitte, Accenture, IBM) or Microsoft itself, expect these technical questions:

### Q1: What is the difference between ROW Context and FILTER Context in DAX?
*   **Model Answer**: 
    > *Row Context* exists when a formula iterates row-by-row through a table (e.g., inside a calculated column or an iterator like `SUMX`). It only knows about the values in the current row. 
    > *Filter Context* is the set of active filters applied to the data model, which are determined by slicers, visual filters, column headers, and row labels. 
    > We use the `CALCULATE` function to perform *context transition*, transforming a Row Context into a Filter Context.

### Q2: Why is a Star Schema preferred over a Snowflake Schema in Power BI?
*   **Model Answer**:
    > A Star Schema reduces the complexity of relationships in the model, leading to faster query execution. Power BI's VertiPaq storage engine is optimized for star schemas because they minimize join depth and reduce table scans. 
    > Snowflake schemas, by normalization, introduce extra relationships and joins, causing higher query execution times (slower DAX measures) and increasing memory footprints.

### Q3: How do you optimize a slow-performing Power BI report?
*   **Model Answer**:
    > To optimize performance, I focus on the following steps:
    > 1. Use **DAX Studio** and Power BI Performance Analyzer to identify slow queries.
    > 2. Reduce the cardinality of columns; I split high-precision DateTime fields into separate Date and Time tables.
    > 3. Eliminate columns that are not used in visuals or DAX calculations, reducing the overall memory footprint.
    > 4. Use variables (`VAR`) in DAX formulas to prevent multiple evaluations of the same calculation.
    > 5. Ensure that all filters are applied directly to the dimension tables rather than using bi-directional filtering.

### Q4: When would you use SUMX instead of SUM in Power BI?
*   **Model Answer**:
    > `SUM` is an aggregate function that scans a single column and sums up the values. 
    > `SUMX` is an iterator. I use `SUMX` when I need to perform a calculation row-by-row across multiple columns before aggregating the result (e.g., multiplying `UnitPrice * Quantity` for each row before summing the totals).

### Q5: How do you handle 30-day Patient Readmission window calculations in DAX?
*   **Model Answer**:
    > I calculate this by using variables to fetch the current patient's ID and current admission date. Then, using `CALCULATE` and `FILTER`, I query the fact table for the previous discharge date of the same patient ID. 
    > Finally, I use `DATEDIFF` to calculate the variance between the current admission and the previous discharge. If it is <= 30 days, I flag it as a readmission.
