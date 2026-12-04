# Cleaning Rules and Definitions

1. Parse pickup and drop-off timestamps; invalid timestamps are rejected.
2. Derive duration in minutes; reject duration <= 0.
3. Reject missing or nonpositive trip distance.
4. Reject missing/negative fare_amount and total_amount.
5. Reject passenger_count outside 1–6.
6. Remove exact duplicate rows after keeping the first occurrence.
7. Preserve all rejected rows in Logs/rejected_records.csv with a rejection_reason.
8. Do not remove statistically unusual but valid trips solely due to an outlier threshold; investigate separately.
9. Feature definitions are documented in Python/feature_engineering.py and Documentation/Data_Dictionary.xlsx.
10. Source distance is likely miles, and total_amount is treated as gross customer charges, not platform revenue.
