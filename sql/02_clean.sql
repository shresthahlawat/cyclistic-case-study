-- 02_clean.sql
-- Build the cleaned table. Removes trips under 60 seconds and over 24 hours.

CREATE OR REPLACE TABLE cyclistic.trips_clean AS
SELECT
  ride_id,
  rideable_type,
  member_casual,
  started_at,
  ended_at,
  TIMESTAMP_DIFF(ended_at, started_at, MINUTE) AS ride_length_min,
  FORMAT_TIMESTAMP('%A', started_at)           AS day_name,
  EXTRACT(DAYOFWEEK FROM started_at)           AS day_num,   -- 1 = Sunday
  EXTRACT(HOUR FROM started_at)                AS start_hour,
  FORMAT_TIMESTAMP('%Y-%m', started_at)        AS ride_month,
  start_station_name, end_station_name,
  start_lat, start_lng, end_lat, end_lng
FROM cyclistic.trips_all
WHERE ride_id IS NOT NULL
  AND started_at IS NOT NULL
  AND ended_at IS NOT NULL
  AND member_casual IN ('member', 'casual')
  AND TIMESTAMP_DIFF(ended_at, started_at, SECOND) BETWEEN 60 AND 86400;

-- Verify
SELECT COUNT(*) AS clean_rows, MIN(started_at) AS first_ride, MAX(started_at) AS last_ride
FROM cyclistic.trips_clean;

-- Breakdown of what was removed
SELECT
  COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, SECOND) < 60) AS under_60_sec,
  COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, SECOND) > 86400) AS over_24_hours
FROM cyclistic.trips_all;
