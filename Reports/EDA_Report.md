# EDA Report — Uber Ride Analytics

## Method
EDA uses only `Clean_Data/analytics_dataset.csv`. Invalid records are separated into `Logs/rejected_records.csv`; chart axes are capped at p99 only for visual readability where indicated, not for KPI calculations.

## Objective 1 — Ride demand patterns
- Peak pickup hour in this extract: 08:00, with 11,661 trips.
- Busiest weekday: Thursday.
- Analyses: trips by hour, weekday, available date, and rounded pickup coordinate cluster.
- Interpretation: use the within-sample temporal pattern to inform provisional shift planning, but validate with more weeks and seasonal data.
- Limitation: no named pickup zones are available.

## Objective 2 — Trip operations
- Average trip duration: 16.97 minutes; median: 11.53 minutes.
- Average trip distance: 3.05 source distance units (likely miles).
- Average calculated speed: 12.87 distance units/hour; the field name `average_speed_kmh` is not literally km/h until distance conversion is applied.
- Analyses: duration and distance distributions, distance vs duration, average duration by hour.
- Recommendation: investigate long-duration routes and hour-level duration changes, controlling for trip distance.

## Objective 3 — Revenue and fare trends
- Sum of `total_amount`: 1,625,053.17 (gross customer-charge proxy).
- Average fare amount: 13.22.
- Top payment method by summed `total_amount`: Credit card.
- Analyses: charges by hour/payment method, fare distribution, fare vs distance.
- Recommendation: monitor fare and payment mix by time, but do not label total customer charges as company revenue or profit.

## Objective 4 — Ride behavior and data quality
- Passenger count distribution and distance/fare categories are charted.
- Fare outliers and long trips are candidates for investigation, not automatic errors.
- Correlation matrix covers passenger count, distance, duration, fare, tips, tolls, total amount, and calculated speed.
- Recommendation: use domain rules alongside IQR/statistical screening; preserve audit trails for all exclusions.

## Files
Charts are in `EDA_Charts/`; KPI tables are in `Reports/kpis_*.csv`; machine-readable summary is `Reports/eda_kpi_summary.json`.
