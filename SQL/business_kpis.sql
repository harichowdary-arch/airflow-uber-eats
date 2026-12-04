-- 1. Total trips
SELECT COUNT(*) AS total_trips FROM analytics_dataset;

-- 2. Trips by hour
SELECT trip_hour, COUNT(*) AS trip_count
FROM analytics_dataset
GROUP BY trip_hour
ORDER BY trip_hour;

-- 3. Trips by weekday
SELECT trip_day, COUNT(*) AS trip_count
FROM analytics_dataset
GROUP BY trip_day_num, trip_day
ORDER BY trip_day_num;

-- 4. Daily trip volume
SELECT trip_date, COUNT(*) AS trip_count
FROM analytics_dataset
GROUP BY trip_date
ORDER BY trip_date;

-- 5. Revenue by hour (gross total amount, not company net revenue)
SELECT trip_hour, SUM(total_amount) AS gross_customer_charge
FROM analytics_dataset
GROUP BY trip_hour
ORDER BY trip_hour;

-- 6. Payment method contribution
SELECT payment_method, COUNT(*) AS trip_count,
       SUM(total_amount) AS gross_customer_charge,
       AVG(total_amount) AS average_total_amount
FROM analytics_dataset
GROUP BY payment_method
ORDER BY gross_customer_charge DESC;

-- 7. Pickup coordinate clusters (not named pickup zones)
SELECT pickup_lat_lon, COUNT(*) AS trip_count,
       SUM(total_amount) AS gross_customer_charge
FROM analytics_dataset
GROUP BY pickup_lat_lon
ORDER BY trip_count DESC;

-- 8. Distance versus duration
SELECT distance_category, COUNT(*) AS trip_count,
       AVG(trip_distance) AS avg_distance_km,
       AVG(trip_duration_minutes) AS avg_duration_minutes,
       AVG(average_speed_kmh) AS avg_speed_kmh
FROM analytics_dataset
GROUP BY distance_category
ORDER BY trip_count DESC;

-- 9. Outlier review using robust IQR thresholds (fare)
WITH stats AS (
  SELECT
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY fare_amount) AS q1,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY fare_amount) AS q3
  FROM analytics_dataset
)
SELECT a.*
FROM analytics_dataset a CROSS JOIN stats s
WHERE a.fare_amount < s.q1 - 1.5 * (s.q3 - s.q1)
   OR a.fare_amount > s.q3 + 1.5 * (s.q3 - s.q1);
