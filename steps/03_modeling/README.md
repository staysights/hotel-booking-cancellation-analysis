# Step 3: Data modeling (star schema)

**Goal:** organize the cleaned table into a model that is easy to filter and calculate on.
**Tool:** Power BI (model view).

## The model

One fact table and six dimensions, linked by one-to-many relationships (one dimension row to many bookings).

| Table | Type | Main fields |
|---|---|---|
| Fact_Bookings | Fact (one row per booking, 87,223 rows) | is_canceled, lead_time, adr, adults, children, babies, nights, booking changes, special requests, keys |
| Dim_Date | Dimension | Date, Month Name, Month Number, Quarter, Year |
| Dim_Hotel | Dimension | hotel |
| Dim_Room | Dimension | Room_Type |
| Dim_Country | Dimension | country |
| Dim_Channel_Segment | Dimension | Segment_ID, distribution_channel, market_segment |
| Dim_Customer_Booking_Type | Dimension | BookingType_Key, customer_type, deposit_type, meal |

Calculated columns group the bookings for the reports: **Lead Time Group** and **Guest Category**.

## Why a star schema

The dimensions stay small and reusable, filters flow from a dimension to the fact table, and the measures stay simple.
-  `star_schema.sql` : modeling in sql
## Images

- `images/model_view.jpg`: the model in Power BI.
- `images/star_schema_erd.png`: the same schema as a diagram.
