# Data Quality Report

## Raw profile
- Rows: 100,000
- Original columns: 19
- Missing cells in raw file: 0
- Exact duplicate rows: 0

## ETL treatment
Rows are rejected if any of the following are true: invalid pickup/drop-off timestamp, nonpositive duration, missing/nonpositive distance, missing/negative fare, missing/negative total amount, passenger count outside 1–6, or exact duplicate after the first occurrence. Every rejected row is saved with a `rejection_reason` in `Logs/rejected_records.csv`.

## Cleaning results
- Clean rows: 99,358
- Rejected rows: 642
- Retained: 99.36%

## Important caveats
- Validation flags are not additive because a row may violate multiple rules.
- Outliers are not automatically removed solely because they are statistically extreme; charts cap display at the 99th percentile where noted, and business outliers should be reviewed.
- Coordinate range validation is not used as a hard exclusion rule. Coordinates can be absent or unusual; inspect before deciding.
- Payment code mapping is a descriptive mapping and unknown codes are labeled `Other/Unknown`.
