---
title: "How a SQL Join Turned 77 Booked Spots into 100"
description: "I traced an inflated reservation total to four trips with multiple guides, tested why DISTINCT failed, and checked the fix against my Oracle results."
date: 2026-12-19
categories: [Databases, Oracle SQL]
tags: [sql, oracle, joins, data-validation, aggregation]
case_study: true
outcome: "Grouping guides by trip restored the original 27 reservations and 77 booked spots."
date_basis: "Lab review and follow-up test documented on December 19, 2026."
source_repository: https://github.com/Jectes/jectes.github.io
source_commit: 6443fda592738dd0e474cf692e834b152ebf1e8f
source_url: https://github.com/Jectes/jectes.github.io/blob/6443fda592738dd0e474cf692e834b152ebf1e8f/assets/sql/oracle-sql-join-counts.sql
permalink: /posts/oracle-sql-join-counts/
toc: true
---

My Oracle lab had **27 reservations and 77 booked spots**. In a follow-up test, I joined the reservations to the guides assigned to each trip. The report suddenly showed **100 spots**. One party of six accounted for 12 of the extras.

## Problem

I wanted one row per reservation, with the party size and the number of guides assigned to that trip. I started with a total I could check against.

```sql
SELECT COUNT(*) AS reservation_count,
       SUM(num_persons) AS total_persons
FROM reservation;
```

![Oracle query result showing 27 reservations and a total party size of 77](/assets/img/case-studies/oracle-sql-join-counts/reservation-totals.webp){: width="608" height="162" }
_The original Oracle result. A person who booked two trips would count toward both trips._

## Environment

The screenshot comes from Oracle SQL and the Colonial Adventure Tours lab. I tested the joins in SQLite using the same reservation IDs, trip IDs, party sizes and guide assignments.

## Investigation

I joined the tables on the trip ID and checked both the row count and the number of distinct reservations.

```sql
SELECT COUNT(*) AS rows_seen,
       COUNT(DISTINCT r.reservation_id) AS bookings,
       SUM(r.num_persons) AS booked_spots
FROM reservation r
JOIN trip_guides g ON g.trip_id = r.trip_id;
```

The query returned 32 rows for 27 reservations. Each row now represented a reservation paired with one guide. On trip 11, a party of six matched three guides. The sum picked up the same six people three times.

| Trip | Party size | Guides | Spots counted | Extra |
| --- | ---: | ---: | ---: | ---: |
| 1 | 4 | 2 | 8 | 4 |
| 2 | 3 | 2 | 6 | 3 |
| 4 | 4 | 2 | 8 | 4 |
| 11 | 6 | 3 | 18 | 12 |
| **Total** | **17** | | **40** | **23** |

Those four bookings explained the entire difference. The other 23 reservations accounted for 60 spots in both queries.

### Why DISTINCT gave me 29

Trips 1 and 4 each had a party of four. Together they booked eight spots. `SUM(DISTINCT num_persons)` counted the value four just once across the entire report. The result was the sum of the seven different party sizes, `1 + 2 + 3 + 4 + 5 + 6 + 8 = 29`.

## Actions

I grouped the guides by trip first. That gave each reservation at most one matching row. A `LEFT JOIN` kept bookings for trips without guides, and `COALESCE` displayed a zero for those trips.

```sql
WITH guide_counts AS (
    SELECT trip_id, COUNT(*) AS guide_count
    FROM trip_guides
    GROUP BY trip_id
)
SELECT r.reservation_id, r.trip_id, r.num_persons,
       COALESCE(g.guide_count, 0) AS guide_count
FROM reservation r
LEFT JOIN guide_counts g ON g.trip_id = r.trip_id;
```

## Validation and outcome

| Check | Rows | Reservations | Booked spots |
| --- | ---: | ---: | ---: |
| Reservations alone | 27 | 27 | 77 |
| Join to every guide | 32 | 27 | 100 |
| Sum distinct party sizes | 32 | 27 | 29 |
| Count guides before joining | 27 | 27 | 77 |

In a separate test with synthetic data, I removed the only guide from a trip with 23 bookings. The inner join kept just four reservations. The left join kept all 27.

## Lessons learned

**The easiest number to trust was 27.** Every query returned 27 distinct reservation IDs, even when the totals were wrong. Before a join, I ask myself, *what does one row represent?* Then I compare the row count, unique IDs and the total I plan to report before and after the join.

For a headcount alone, the first query is enough. I only need the extra join when the report calls for guide information.

## Source record

I documented this lab review on December 19, 2026. The original exercise used the Colonial Adventure Tours sample data from *A Guide to SQL*, ninth edition, by Philip J. Pratt and Mary Z. Last.

- [Original Oracle totals on GitHub](https://github.com/Jectes/jectes.github.io/blob/6443fda592738dd0e474cf692e834b152ebf1e8f/assets/img/case-studies/oracle-sql-join-counts/reservation-totals.webp)
- [Run the standalone SQL example](https://github.com/Jectes/jectes.github.io/blob/6443fda592738dd0e474cf692e834b152ebf1e8f/assets/sql/oracle-sql-join-counts.sql) in an Oracle worksheet. It uses synthetic bookings and creates no tables. Remove the guide assignment for trip 10 to try the missing-guide test.
