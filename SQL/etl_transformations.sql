DROP TABLE IF EXISTS analytics_dataset_sql;

CREATE TABLE analytics_dataset_sql AS
WITH typed AS (
    SELECT
        r.*,
        EXTRACT(EPOCH FROM (tpep_dropoff_datetime - tpep_pickup_datetime)) / 60.0 AS trip_duration_minutes,
        ROW_NUMBER() OVER (
            PARTITION BY VendorID, tpep_pickup_datetime, tpep_dropoff_datetime,
                         passenger_count, trip_distance, pickup_longitude, pickup_latitude,
                         RatecodeID, store_and_fwd_flag, dropoff_longitude, dropoff_latitude,
                         payment_type, fare_amount, extra, mta_tax, tip_amount, tolls_amount,
                         improvement_surcharge, total_amount
            ORDER BY tpep_pickup_datetime
        ) AS duplicate_rank
    FROM raw_trips r
),
valid AS (
    SELECT *
    FROM typed
    WHERE tpep_pickup_datetime IS NOT NULL
      AND tpep_dropoff_datetime IS NOT NULL
      AND trip_duration_minutes > 0
      AND trip_distance > 0
      AND fare_amount >= 0
      AND total_amount >= 0
      AND passenger_count BETWEEN 1 AND 6
      AND duplicate_rank = 1
),
fare_thresholds AS (
    SELECT
        PERCENTILE_CONT(1.0/3.0) WITHIN GROUP (ORDER BY fare_amount) AS fare_q33,
        PERCENTILE_CONT(2.0/3.0) WITHIN GROUP (ORDER BY fare_amount) AS fare_q67
    FROM valid
)
SELECT
    v.*,
    EXTRACT(HOUR FROM tpep_pickup_datetime)::INTEGER AS trip_hour,
    TO_CHAR(tpep_pickup_datetime, 'Day') AS trip_day,
    EXTRACT(ISODOW FROM tpep_pickup_datetime)::INTEGER - 1 AS trip_day_num,
    TO_CHAR(tpep_pickup_datetime, 'YYYY-MM-DD') AS trip_date,
    TO_CHAR(tpep_pickup_datetime, 'Month') AS trip_month,
    EXTRACT(MONTH FROM tpep_pickup_datetime)::INTEGER AS trip_month_num,
    CASE WHEN EXTRACT(ISODOW FROM tpep_pickup_datetime) IN (6,7) THEN 'Yes' ELSE 'No' END AS is_weekend,
    CASE
        WHEN EXTRACT(HOUR FROM tpep_pickup_datetime) BETWEEN 5 AND 10 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM tpep_pickup_datetime) BETWEEN 11 AND 16 THEN 'Afternoon'
        WHEN EXTRACT(HOUR FROM tpep_pickup_datetime) BETWEEN 17 AND 20 THEN 'Evening'
        ELSE 'Night'
    END AS time_slot,
    fare_amount / NULLIF(trip_distance, 0) AS fare_per_km,
    trip_distance / NULLIF(trip_duration_minutes / 60.0, 0) AS average_speed_kmh,
    CASE
        WHEN trip_distance < 2 THEN 'Short'
        WHEN trip_distance <= 10 THEN 'Medium'
        ELSE 'Long'
    END AS distance_category,
    CASE
        WHEN fare_amount <= fare_thresholds.fare_q33 THEN 'Low'
        WHEN fare_amount <= fare_thresholds.fare_q67 THEN 'Medium'
        ELSE 'High'
    END AS fare_category,
    CASE payment_type
        WHEN 1 THEN 'Credit card'
        WHEN 2 THEN 'Cash'
        WHEN 3 THEN 'No charge'
        WHEN 4 THEN 'Dispute'
        WHEN 5 THEN 'Unknown'
        WHEN 6 THEN 'Voided trip'
        ELSE 'Other/Unknown'
    END AS payment_method,
    ROUND(pickup_latitude::numeric, 3)::text || ', ' || ROUND(pickup_longitude::numeric, 3)::text AS pickup_lat_lon,
    ROUND(dropoff_latitude::numeric, 3)::text || ', ' || ROUND(dropoff_longitude::numeric, 3)::text AS dropoff_lat_lon,
    total_amount / NULLIF(passenger_count, 0) AS fare_per_passenger
FROM valid v
CROSS JOIN fare_thresholds;

-- SQL output row count and basic reconciliation
SELECT COUNT(*) AS analytics_rows FROM analytics_dataset_sql;
SELECT COUNT(*) AS nonpositive_duration_rows
FROM analytics_dataset_sql
WHERE trip_duration_minutes <= 0;
