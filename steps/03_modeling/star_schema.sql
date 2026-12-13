/* =====================================================================
   02_star_schema.sql  (T-SQL) - builds the warehouse that Power BI consumes
   Grain of fact_bookings: one row per booking. 6 dimensions, surrogate integer keys.
   Run after 01_cleaning_and_staging.sql.
   ===================================================================== */
-- Dimensions -----------------------------------------------------------
SELECT ROW_NUMBER() OVER (ORDER BY hotel) AS hotel_key, hotel
INTO dim_hotel FROM (SELECT DISTINCT hotel FROM dbo.bookings) x;

SELECT ROW_NUMBER() OVER (ORDER BY country) AS country_key, country
INTO dim_country FROM (SELECT DISTINCT country FROM dbo.bookings) x;

SELECT ROW_NUMBER() OVER (ORDER BY market_segment, distribution_channel) AS segment_key, market_segment, distribution_channel
INTO dim_channel_segment FROM (SELECT DISTINCT market_segment, distribution_channel FROM dbo.bookings) x;

SELECT ROW_NUMBER() OVER (ORDER BY customer_type, deposit_type, meal) AS booking_type_key, customer_type, deposit_type, meal
INTO dim_customer_booking_type FROM (SELECT DISTINCT customer_type, deposit_type, meal FROM dbo.bookings) x;

SELECT ROW_NUMBER() OVER (ORDER BY room_type) AS room_key, room_type
INTO dim_room FROM (SELECT reserved_room_type AS room_type FROM dbo.bookings
                    UNION SELECT assigned_room_type FROM dbo.bookings) x;

;WITH d AS (SELECT DISTINCT arrival_date AS [date] FROM dbo.bookings)
SELECT CONVERT(INT, FORMAT([date],'yyyyMMdd')) AS date_key, [date],
       YEAR([date]) AS [year], MONTH([date]) AS month_num, DATENAME(MONTH,[date]) AS month_name, DATEPART(QUARTER,[date]) AS [quarter]
INTO dim_date FROM d;

-- Fact -------------------------------------------------------------------
SELECT b.booking_id,
       CONVERT(INT, FORMAT(b.arrival_date,'yyyyMMdd')) AS date_key,
       h.hotel_key, c.country_key, s.segment_key, t.booking_type_key,
       rr.room_key AS reserved_room_key, ar.room_key AS assigned_room_key,
       b.is_canceled, b.lead_time, b.total_nights, b.total_guests, b.adults, b.children, b.babies,
       b.adr, CAST(b.adr * b.total_nights AS DECIMAL(12,2)) AS booked_revenue,
       b.is_repeated_guest, b.previous_cancellations, b.booking_changes, b.days_in_waiting_list,
       b.total_of_special_requests, b.required_car_parking_spaces
INTO fact_bookings
FROM dbo.bookings b
JOIN dim_hotel h                   ON h.hotel = b.hotel
JOIN dim_country c                 ON c.country = b.country
JOIN dim_channel_segment s         ON s.market_segment = b.market_segment AND s.distribution_channel = b.distribution_channel
JOIN dim_customer_booking_type t   ON t.customer_type = b.customer_type AND t.deposit_type = b.deposit_type AND t.meal = b.meal
JOIN dim_room rr                   ON rr.room_type = b.reserved_room_type
JOIN dim_room ar                   ON ar.room_type = b.assigned_room_type;

-- Integrity check: must equal 87,223 (no booking lost or duplicated by the joins)
SELECT COUNT(*) AS fact_rows, SUM(CAST(is_canceled AS INT)) AS canceled FROM fact_bookings;   -- 87,223 / 24,004
