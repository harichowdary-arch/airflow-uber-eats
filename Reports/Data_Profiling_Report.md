# Data Profiling Report

- **Rows:** 100,000
- **Original columns:** 19
- **Missing cells:** 0
- **Exact duplicate rows:** 0
- **Clean output rows:** 99,358
- **Rejected rows:** 642

See `Initial_Column_Profile.csv`, `Initial_Summary_Statistics.csv`, `Initial_Quality_Checks.csv`, `etl_audit.csv`, and `Data_Dictionary.xlsx` for field-level details and validation counts.

## Profiling interpretation
The two timestamps must be parsed to datetime for duration and time-based analysis. Numeric fare/distance fields need range checks. The data contains 19 original fields, including fare components, payment code, passenger count, and coordinates.
