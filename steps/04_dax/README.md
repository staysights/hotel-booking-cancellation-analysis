# Step 4: DAX measures

**Goal:** define the numbers the dashboard shows.
**Tool:** Power BI (DAX query view).

## Measures in the report

| Measure | DAX |
|---|---|
| Total Bookings | `COUNTROWS('Fact_Bookings')` |
| Canceled Bookings | `CALCULATE(COUNTROWS('Fact_Bookings'), 'Fact_Bookings'[is_canceled] = 1)` |
| Cancellation Rate | `DIVIDE([Canceled Bookings], [Total Bookings], 0)` |
| Average ADR | `AVERAGE('Fact_Bookings'[adr])` |
| Total Nights | `SUMX('Fact_Bookings', 'Fact_Bookings'[stays_in_weekend_nights] + 'Fact_Bookings'[stays_in_week_nights])` |

## Check

Running the measures in the DAX query view returns **87,223** bookings, **24,004** canceled, a rate of **0.28**, an average ADR of **106.46** and **316,489** nights. These match the SQL results in step 2.

## Files

- `measures.dax`: the five measures above, plus extra revenue and seasonality measures (realized revenue, lost revenue, month-over-month growth, year-to-date, country rank). Add the extra ones to the report if you use them.
- `images/dax_query_view.jpg`: the DAX query view with the results.
