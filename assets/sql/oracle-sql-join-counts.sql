-- Oracle SQL lab | How a join changes a reservation total
-- Run the entire statement in an Oracle worksheet. It only reads data.
-- The sample is self-contained. It creates no tables and needs no setup.
--
-- These synthetic bookings reproduce the party sizes and guide counts
-- from the lab with new IDs and just five trips. The first 23 bookings
-- share a single-guide trip. The last four have 2, 2, 2 and 3 guides.
-- No names, customer records or dates are needed.
--
-- Expected output
-- Method                     Rows seen    Bookings    Places
-- 1. Reservations                   27          27        77
-- 2. Join every guide               32          27       100
-- 3. Sum distinct sizes             32          27        29
-- 4. Group guides first             27          27        77
--
-- Try removing the guide row for trip 10. The inner join will then
-- drop 23 bookings. The grouped LEFT JOIN will still keep all 27.
WITH reservation (reservation_id, trip_id, num_persons) AS (
    SELECT 101, 10, 1 FROM dual UNION ALL
    SELECT 102, 10, 1 FROM dual UNION ALL
    SELECT 103, 10, 1 FROM dual UNION ALL
    SELECT 104, 10, 1 FROM dual UNION ALL
    SELECT 105, 10, 1 FROM dual UNION ALL
    SELECT 106, 10, 1 FROM dual UNION ALL
    SELECT 107, 10, 2 FROM dual UNION ALL
    SELECT 108, 10, 2 FROM dual UNION ALL
    SELECT 109, 10, 2 FROM dual UNION ALL
    SELECT 110, 10, 2 FROM dual UNION ALL
    SELECT 111, 10, 2 FROM dual UNION ALL
    SELECT 112, 10, 2 FROM dual UNION ALL
    SELECT 113, 10, 2 FROM dual UNION ALL
    SELECT 114, 10, 2 FROM dual UNION ALL
    SELECT 115, 10, 2 FROM dual UNION ALL
    SELECT 116, 10, 3 FROM dual UNION ALL
    SELECT 117, 10, 3 FROM dual UNION ALL
    SELECT 118, 10, 3 FROM dual UNION ALL
    SELECT 119, 10, 4 FROM dual UNION ALL
    SELECT 120, 10, 4 FROM dual UNION ALL
    SELECT 121, 10, 5 FROM dual UNION ALL
    SELECT 122, 10, 6 FROM dual UNION ALL
    SELECT 123, 10, 8 FROM dual UNION ALL
    SELECT 124, 20, 4 FROM dual UNION ALL
    SELECT 125, 30, 3 FROM dual UNION ALL
    SELECT 126, 40, 4 FROM dual UNION ALL
    SELECT 127, 50, 6 FROM dual
),
trip_guides (trip_id, guide_num) AS (
    SELECT 10, 1 FROM dual UNION ALL
    SELECT 20, 1 FROM dual UNION ALL
    SELECT 20, 2 FROM dual UNION ALL
    SELECT 30, 2 FROM dual UNION ALL
    SELECT 30, 3 FROM dual UNION ALL
    SELECT 40, 3 FROM dual UNION ALL
    SELECT 40, 4 FROM dual UNION ALL
    SELECT 50, 1 FROM dual UNION ALL
    SELECT 50, 2 FROM dual UNION ALL
    SELECT 50, 3 FROM dual
),
expanded AS (
    SELECT r.reservation_id, r.num_persons, g.guide_num
    FROM reservation r
    JOIN trip_guides g ON g.trip_id = r.trip_id
),
guide_counts AS (
    SELECT trip_id, COUNT(*) AS guide_count
    FROM trip_guides
    GROUP BY trip_id
),
one_per_booking AS (
    SELECT r.reservation_id, r.num_persons,
           COALESCE(g.guide_count, 0) AS guide_count
    FROM reservation r
    LEFT JOIN guide_counts g ON g.trip_id = r.trip_id
)
SELECT '1. Reservations' AS method, COUNT(*) AS rows_seen,
       COUNT(DISTINCT reservation_id) AS bookings,
       SUM(num_persons) AS places
FROM reservation
UNION ALL
SELECT '2. Join every guide', COUNT(*),
       COUNT(DISTINCT reservation_id), SUM(num_persons)
FROM expanded
UNION ALL
SELECT '3. Sum distinct sizes', COUNT(*),
       COUNT(DISTINCT reservation_id), SUM(DISTINCT num_persons)
FROM expanded
UNION ALL
SELECT '4. Group guides first', COUNT(*),
       COUNT(DISTINCT reservation_id), SUM(num_persons)
FROM one_per_booking
ORDER BY 1;
