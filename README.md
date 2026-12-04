# Uber Ride Analytics — End-to-End ETL & EDA Capstone

## Project status
This package contains a reproducible end-to-end implementation using the supplied 100K-row CSV. It includes raw data, ETL, analytics-ready data, SQL, EDA notebook, charts, reports, data dictionary, and presentation.

## Important scope note
Although the capstone brief describes Uber India, the provided CSV schema (`tpep_*`, `RatecodeID`, `mta_tax`, NYC coordinates) indicates NYC taxi transaction data. The generated analysis must not be presented as direct evidence about Uber India. The file's observed pickup timestamps run from 2016-03-01 00:00:00 through 2016-03-10 14:27:09.

## Folder structure
```text
Uber_Capstone/
├── Raw_Data/
│   └── uber_data.csv
├── Clean_Data/
│   └── analytics_dataset.csv
├── SQL/
│   ├── data_profiling.sql
│   ├── validation_queries.sql
│   └── business_kpis.sql
├── Python/
│   ├── etl.py
│   ├── feature_engineering.py
│   └── eda.ipynb
├── Reports/
│   ├── Data_Understanding_Report.pdf / .md
│   ├── Data_Profiling_Report.pdf / .md
│   ├── Data_Quality_Report.pdf / .md
│   ├── EDA_Report.pdf / .md
│   ├── Executive_Summary.pdf / .md
│   ├── initial profiles and KPI CSVs
│   └── etl_audit.csv / eda_kpi_summary.json
├── Presentation/
│   └── Uber_Ride_Analytics_Presentation.pptx
├── Documentation/
│   └── Data_Dictionary.xlsx
├── EDA_Charts/
├── Logs/
│   └── rejected_records.csv
└── README.md
```

## 1. Open the project
1. Download and extract `Uber_Capstone_Complete.zip`.
2. Open the extracted `Uber_Capstone` folder in VS Code (File → Open Folder).
3. Open Terminal → New Terminal. Ensure terminal current directory is the project root (the folder containing `Raw_Data`, `Python`, `SQL`).

## 2. Install Python
Use Python 3.10+ if available. Verify:
```bash
python --version
```
On some systems use `python3` instead of `python`.

## 3. Create an environment and install dependencies
Windows PowerShell:
```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install pandas numpy matplotlib seaborn jupyter nbformat openpyxl reportlab python-pptx
```
macOS/Linux:
```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install pandas numpy matplotlib seaborn jupyter nbformat openpyxl reportlab python-pptx
```

## 4. Run ETL first
From the project root:
```bash
python Python/etl.py
```
This recreates `Clean_Data/analytics_dataset.csv`, `Logs/rejected_records.csv`, and `Reports/etl_audit.csv`. Do not run the notebook before this step if you have replaced the raw file.

## 5. Run the EDA notebook
From the project root:
```bash
jupyter notebook
```
Then open `Python/eda.ipynb` in the Jupyter browser and run Kernel → Restart & Run All. Alternatively open the notebook in VS Code and select the `.venv` Python kernel, then Run All.

The notebook reads `Clean_Data/analytics_dataset.csv` and produces visible analysis outputs. Pre-generated charts are already available in `EDA_Charts/`.

## 6. SQL files
The SQL files include profiling, validation, business KPIs, and a PostgreSQL-style ETL transformation alternative. They assume you load the CSV into a database table called `raw_trips` and the cleaned output into `analytics_dataset`. SQL import and timestamp syntax vary by database (PostgreSQL, MySQL, SQL Server, SQLite). The SQL file comments flag dialect-sensitive parts. Run the profiling/validation files against `raw_trips`, and business KPIs against `analytics_dataset`.

## 7. Deliverables to submit
- `Reports/Data_Understanding_Report.pdf`
- `Reports/Data_Profiling_Report.pdf`
- `Reports/Data_Quality_Report.pdf`
- `Clean_Data/analytics_dataset.csv`
- `SQL/` all four SQL files
- `Python/etl.py`, `Python/feature_engineering.py`, `Python/eda.ipynb`
- `Reports/EDA_Report.pdf`
- `Reports/Executive_Summary.pdf`
- `Presentation/Uber_Ride_Analytics_Presentation.pptx`
- `Documentation/Data_Dictionary.xlsx`
- `README.md`
- Keep `Logs/rejected_records.csv` as evidence of transparent data cleaning.

## 8. Cleaning rules and caveats
- Invalid/missing timestamps, duration <= 0, missing/nonpositive distance, missing/negative fare or total amount, passenger count outside 1–6, and exact duplicate rows are rejected and logged.
- Rejected categories can overlap; do not add individual flag counts to estimate rejected rows.
- Distance category: Short <2, Medium 2–10, Long >10 source distance units.
- Fare category: Low/Medium/High using 33rd and 67th percentile thresholds calculated from the valid data.
- Source distance is likely miles. `fare_per_km` and `average_speed_kmh` are retained as assignment-oriented feature names but should be converted/corrected before literal unit interpretation.
- `total_amount` is gross customer charges, not platform revenue/profit.
- Rounded coordinate clusters are not named pickup zones.
- Do not fabricate findings for months/dates absent from the source.

## 9. Suggested presentation flow
1. Business problem and scope
2. Dataset and limitations
3. Profiling and data quality
4. ETL process and validation
5. Demand analysis
6. Operational analysis
7. Fare/payment analysis
8. Behavior and outliers
9. Recommendations and next steps
