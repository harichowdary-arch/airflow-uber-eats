# Data Understanding Report — Uber Ride Analytics

## 1. Purpose
This project demonstrates an end-to-end analytics workflow: data understanding, profiling, quality assessment, ETL, feature engineering, EDA, and business recommendations.

## 2. Dataset and scope
- Source file: `Raw_Data/uber_data.csv`
- Source: [Kaggle Uber Dataset](https://www.kaggle.com/datasets/praveenluppunda/uber-dataset) (as specified in the assignment)
- Raw rows: 100,000
- Original columns: 19
- Observed pickup timestamp range: 2016-03-01 00:00:00 to 2016-03-10 14:27:09
- Geography: the schema and coordinates indicate NYC taxi trips, not Uber India trips.
- Time coverage: the provided file covers only the observed period above; monthly/yearly conclusions beyond it are not supported.

## 3. Key attributes
Timestamp fields identify trip start/end. `trip_distance`, passenger count, payment code, fare components, total amount, and pickup/drop-off coordinates support operational, revenue-proxy, and behavior analysis. See `Documentation/Data_Dictionary.xlsx` for the full field-by-field dictionary.

## 4. Business questions mapped to available data
1. Demand: trips by hour, weekday, date, and rounded pickup/drop-off coordinate cluster.
2. Operations: duration, distance, average speed (unit caveat applies), duration by hour, and distance-duration relationship.
3. Revenue/fare: total customer charges, fare, hourly charges, payment method, fare-distance relationship.
4. Ride behavior/quality: distance, duration, fare and passenger distributions, outlier screening, correlations.

## 5. Important limitations
- No named pickup/drop-off zones are supplied; rounded coordinates are used as approximate clusters.
- `total_amount` is treated as gross customer charges reported by the dataset, not company net revenue or profit.
- `trip_distance` follows the NYC taxi schema and is likely miles. Consequently `fare_per_km` and `average_speed_kmh` require unit conversion before literal interpretation; the generated feature names are retained to satisfy the assignment but explicitly flagged.
- The source includes taxi-specific fields such as `tpep_*`, `RatecodeID`, and `mta_tax`; do not describe the results as direct evidence about Uber India.
