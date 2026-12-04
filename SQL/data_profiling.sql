SELECT COUNT(*) AS total_rows FROM raw_trips;

SELECT COUNT(*) AS total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE LOWER(TABLE_NAME) = 'raw_trips';

SELECT
  SUM(CASE WHEN tpep_pickup_datetime IS NULL THEN 1 ELSE 0 END) AS null_pickup_ts,
  SUM(CASE WHEN tpep_dropoff_datetime IS NULL THEN 1 ELSE 0 END) AS null_dropoff_ts,
  SUM(CASE WHEN passenger_count IS NULL THEN 1 ELSE 0 END) AS null_passenger_count,
  SUM(CASE WHEN trip_distance IS NULL THEN 1 ELSE 0 END) AS null_trip_distance,
  SUM(CASE WHEN fare_amount IS NULL THEN 1 ELSE 0 END) AS null_fare_amount,
  SUM(CASE WHEN total_amount IS NULL THEN 1 ELSE 0 END) AS null_total_amount
FROM raw_trips;

SELECT passenger_count, COUNT(*) AS trip_count
FROM raw_trips
GROUP BY passenger_count
ORDER BY passenger_count;

SELECT payment_type, COUNT(*) AS trip_count, SUM(total_amount) AS total_amount
FROM raw_trips
GROUP BY payment_type
ORDER BY trip_count DESC;

SELECT
  MIN(trip_distance) AS min_distance,
  AVG(trip_distance) AS avg_distance,
  MAX(trip_distance) AS max_distance,
  MIN(fare_amount) AS min_fare,
  AVG(fare_amount) AS avg_fare,
  MAX(fare_amount) AS max_fare
FROM raw_trips;
