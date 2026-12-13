# Step 2: SQL questions

**Goal:** answer business questions about bookings, cancellations, guests and revenue with SQL.
**Tool:** Microsoft SQL Server.
**Input:** the cleaned CSV from step 1.

## How the data was loaded

1. In SQL Server Management Studio, import the cleaned CSV as a flat file into a table named `bookings` (right-click the database > Tasks > Import Flat File).
2. Set typed columns: `BIT` (is_canceled, is_repeated_guest), `TINYINT` (nights, guests, counts), `SMALLINT` (lead_time, agent, company), `DECIMAL(8,2)` (adr), `DATE` (arrival_date), `CHAR` (meal, room types) and `VARCHAR` (hotel, country, segments).
3. Check the table with `INFORMATION_SCHEMA.COLUMNS`.

## The six questions and the answers

| # | Question | Answer |
|---|---|---|
| 1 | Is the table clean and typed correctly? | 0 missing values, 0 duplicate rows, 35 typed columns. 1,474 kept bookings have ADR = 0 |
| 2 | How do the hotels differ in volume, lead time and ADR? | City: 53,269 bookings, 77.8 days, €111. Resort: 33,954 bookings, 83.4 days, €99 |
| 3 | How many bookings are canceled, and where? | 24,004 of 87,223 (27.5%). City 30.09%, Resort 23.48% |
| 4 | How long do guests stay, and do they return? | Stay 3.14 (City) and 4.39 (Resort) nights. Repeat guests 3.11% and 5.02% |
| 5 | How much revenue do kept bookings represent? | €22.97M estimated. City €12.15M, Resort €10.82M. €363 per booking, €104 per night |
| 6 | When do we earn the most? | 2015 (Jul–Dec) €3.76M, 2016 €10.38M, 2017 (Jan–Aug) €8.82M. Peak July–August. 220,255 occupied nights |

## A sample query (CTE)

```sql
WITH hotel_totals AS (
  SELECT hotel, COUNT(booking_id) AS total_bookings,
         SUM(is_canceled) AS canceled_bookings
  FROM bookings GROUP BY hotel)
SELECT hotel,
  ROUND(CAST(canceled_bookings AS FLOAT)
        / total_bookings * 100, 2) AS cancellation_rate
FROM hotel_totals;
```

Techniques used: CTE, aggregation with GROUP BY, CAST, ROUND, NULLIF, date functions (YEAR, MONTH) and INFORMATION_SCHEMA.

## Files

- `queries.sql`: all queries.
- `sql_analysis_report.pdf`: the queries with their results, slide by slide.
