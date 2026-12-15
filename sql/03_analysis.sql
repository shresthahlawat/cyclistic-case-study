-- 03_analysis.sql
-- Analysis queries. Results were exported as CSV for the Tableau Public dashboard.

-- Query 1: share of rides by rider type
SELECT member_casual,
       COUNT(*) AS rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_rides
FROM cyclistic.trips_clean
GROUP BY member_casual;

-- Query 2: ride length by rider type (average, median, max)
SELECT member_casual,
       ROUND(AVG(ride_length_min), 1) AS avg_min,
       APPROX_QUANTILES(ride_length_min, 2)[OFFSET(1)] AS median_min,
       MAX(ride_length_min) AS max_min
FROM cyclistic.trips_clean
GROUP BY member_casual;

-- Query 3: rides and average length by weekday (1 = Sunday)  -> q3_weekday.csv
SELECT day_num, day_name, member_casual,
       COUNT(*) AS rides,
       ROUND(AVG(ride_length_min), 1) AS avg_min
FROM cyclistic.trips_clean
GROUP BY day_num, day_name, member_casual
ORDER BY day_num, member_casual;

-- Query 4: rides by hour of day  -> q4_hour.csv
SELECT start_hour, member_casual, COUNT(*) AS rides
FROM cyclistic.trips_clean
GROUP BY start_hour, member_casual
ORDER BY start_hour, member_casual;

-- Query 5: rides by month, leaving out 61 rides that began in May  -> q5_month.csv
SELECT ride_month, member_casual, COUNT(*) AS rides
FROM cyclistic.trips_clean
WHERE ride_month >= '2026-06'
GROUP BY ride_month, member_casual
ORDER BY ride_month, member_casual;

-- Query 6: bike type mix within each rider type
SELECT member_casual, rideable_type,
       COUNT(*) AS rides,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY member_casual), 1) AS pct_within_group
FROM cyclistic.trips_clean
GROUP BY member_casual, rideable_type
ORDER BY member_casual, rides DESC;

-- Query 4b: each group's three busiest hours
SELECT member_casual, start_hour, COUNT(*) AS rides
FROM cyclistic.trips_clean
GROUP BY member_casual, start_hour
QUALIFY ROW_NUMBER() OVER (PARTITION BY member_casual ORDER BY COUNT(*) DESC) <= 3
ORDER BY member_casual, rides DESC;
