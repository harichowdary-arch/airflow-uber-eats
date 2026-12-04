-- Validation rules to run against raw_trips.

SELECT COUNT(*) AS invalid_timestamps
FROM raw_trips
WHERE tpep_pickup_datetime IS NULL OR tpep_dropoff_datetime IS NULL;

SELECT COUNT(*) AS nonpositive_distance
FROM raw_trips
WHERE trip_distance IS NULL OR trip_distance <= 0;

SELECT COUNT(*) AS negative_fares
FROM raw_trips
WHERE fare_amount IS NULL OR fare_amount < 0;

SELECT COUNT(*) AS negative_total_amount
FROM raw_trips
WHERE total_amount IS NULL OR total_amount < 0;

SELECT COUNT(*) AS impossible_passenger_counts
FROM raw_trips
WHERE passenger_count IS NULL OR passenger_count < 1 OR passenger_count > 6;

-- PostgreSQL-style duration validation:
SELECT COUNT(*) AS nonpositive_duration
FROM raw_trips
WHERE tpep_dropoff_datetime <= tpep_pickup_datetime;

-- Duplicate candidates based on all business fields (portable SQL may require listing all columns):
SELECT VendorID, tpep_pickup_datetime, tpep_dropoff_datetime, passenger_count,
       trip_distance, fare_amount, total_amount, COUNT(*) AS duplicate_count
FROM raw_trips
GROUP BY VendorID, tpep_pickup_datetime, tpep_dropoff_datetime, passenger_count,
         trip_distance, fare_amount, total_amount
HAVING COUNT(*) > 1;