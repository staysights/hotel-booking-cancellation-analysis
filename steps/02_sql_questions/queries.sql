/* =====================================================================
   03_advanced_analysis.sql (T-SQL) - CTEs, window functions and multi-table joins on the star schema.
   "Expected" values were computed independently in Python on the cleaned data: compare after you run.
   Estimated revenue = ADR x nights on non-canceled bookings (no payment data in the dataset).
   ===================================================================== */

-- Q1. Monthly revenue with month-over-month growth (LAG)
WITH monthly AS (
    SELECT d.[year], d.month_num, SUM(f.booked_revenue) AS revenue
    FROM fact_bookings f JOIN dim_date d ON d.date_key = f.date_key
    WHERE f.is_canceled = 0 GROUP BY d.[year], d.month_num)
SELECT [year], month_num, revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY [year], month_num)) * 100.0
             / NULLIF(LAG(revenue) OVER (ORDER BY [year], month_num), 0), 1) AS mom_pct
FROM monthly ORDER BY [year], month_num;
-- Expected: largest rise Feb-2016 +82.5% ; largest fall Nov-2015 -53.6% ; Aug-2017 = $1.84M ; Jan-2016 = $0.24M

-- Q2. Running revenue total inside each year (SUM OVER with PARTITION)
WITH monthly AS (
    SELECT d.[year], d.month_num, SUM(f.booked_revenue) AS revenue
    FROM fact_bookings f JOIN dim_date d ON d.date_key = f.date_key WHERE f.is_canceled = 0 GROUP BY d.[year], d.month_num)
SELECT [year], month_num, revenue,
       SUM(revenue) OVER (PARTITION BY [year] ORDER BY month_num ROWS UNBOUNDED PRECEDING) AS ytd_revenue
FROM monthly ORDER BY [year], month_num;
-- Expected year-end totals: 2015 $3.76M (Jul-Dec) | 2016 $10.38M | 2017 $8.82M (Jan-Aug)

-- Q3. Cancellation rate and share of all cancellations by lead-time group (CASE + SUM() OVER())
WITH grp AS (
    SELECT CASE WHEN lead_time <= 7 THEN '1: 0-7' WHEN lead_time <= 30 THEN '2: 8-30' WHEN lead_time <= 90 THEN '3: 31-90'
                WHEN lead_time <= 180 THEN '4: 91-180' ELSE '5: 181+' END AS lead_group, is_canceled
    FROM fact_bookings),
agg AS (SELECT lead_group, COUNT(*) AS bookings, SUM(CAST(is_canceled AS INT)) AS canceled FROM grp GROUP BY lead_group)
SELECT lead_group, bookings, canceled,
       ROUND(canceled * 100.0 / bookings, 1)                      AS cancel_rate_pct,
       ROUND(canceled * 100.0 / SUM(canceled) OVER (), 1)         AS share_of_all_cancellations_pct
FROM agg ORDER BY lead_group;
-- Expected cancel rate: 8.4 | 25.4 | 32.0 | 35.0 | 39.7 ; bookings made 90+ days ahead = 34% of bookings but 46% of cancellations

-- Q4. Top 5 countries per hotel with RANK (join to 3 dimensions)
WITH c AS (
    SELECT h.hotel, co.country, COUNT(*) AS bookings, AVG(CAST(f.is_canceled AS FLOAT)) * 100 AS cancel_rate
    FROM fact_bookings f JOIN dim_hotel h ON h.hotel_key = f.hotel_key JOIN dim_country co ON co.country_key = f.country_key
    GROUP BY h.hotel, co.country),
r AS (SELECT *, RANK() OVER (PARTITION BY hotel ORDER BY bookings DESC) AS rnk FROM c)
SELECT hotel, rnk, country, bookings, ROUND(cancel_rate,1) AS cancel_rate_pct FROM r WHERE rnk <= 5 ORDER BY hotel, rnk;
-- Expected overall: Portugal (PRT) 27,349 bookings = 31%, cancel rate 35.7%

-- Q5. Cancellation rate by market segment x hotel (fact + 2 dimensions)
SELECT s.market_segment, h.hotel, COUNT(*) AS bookings,
       ROUND(AVG(CAST(f.is_canceled AS FLOAT)) * 100, 1) AS cancel_rate_pct
FROM fact_bookings f JOIN dim_channel_segment s ON s.segment_key = f.segment_key JOIN dim_hotel h ON h.hotel_key = f.hotel_key
GROUP BY s.market_segment, h.hotel ORDER BY s.market_segment, h.hotel;
-- Expected overall: Online TA 51,552 bookings (59%) cancel 35.4% | Direct 14.7% | Corporate 12.1% | Groups 27.1%

-- Q6. Lead-time quartiles with NTILE
WITH q AS (SELECT is_canceled, lead_time, NTILE(4) OVER (ORDER BY lead_time) AS lead_quartile FROM fact_bookings)
SELECT lead_quartile, MIN(lead_time) AS from_days, MAX(lead_time) AS to_days, COUNT(*) AS bookings,
       ROUND(AVG(CAST(is_canceled AS FLOAT)) * 100, 1) AS cancel_rate_pct
FROM q GROUP BY lead_quartile ORDER BY lead_quartile;   -- cancel rate must rise with each quartile

-- Q7. Same-period year-over-year revenue, Jan-Aug (LAG by month)
WITH m AS (SELECT d.[year], d.month_num, SUM(f.booked_revenue) AS revenue
           FROM fact_bookings f JOIN dim_date d ON d.date_key = f.date_key WHERE f.is_canceled = 0 AND d.month_num <= 8 GROUP BY d.[year], d.month_num)
SELECT [year], month_num, revenue,
       ROUND((revenue - LAG(revenue) OVER (PARTITION BY month_num ORDER BY [year])) * 100.0 / NULLIF(LAG(revenue) OVER (PARTITION BY month_num ORDER BY [year]),0), 1) AS yoy_pct
FROM m ORDER BY month_num, [year];
-- Expected: Jan-Aug 2017 total is +23% vs Jan-Aug 2016
