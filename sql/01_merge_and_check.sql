-- 01_merge_and_check.sql
-- Merge the six monthly tables (June to November 2026) and check data quality.

CREATE OR REPLACE TABLE cyclistic.trips_all AS
SELECT * FROM `cyclistic.trips_2026*`;

SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT ride_id) AS unique_rides,
  COUNTIF(start_station_name IS NULL) AS no_start_station,
  COUNTIF(end_station_name IS NULL) AS no_end_station,
  COUNTIF(ended_at <= started_at) AS zero_or_negative,
  COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, HOUR) >= 24) AS over_24_hours
FROM cyclistic.trips_all;
