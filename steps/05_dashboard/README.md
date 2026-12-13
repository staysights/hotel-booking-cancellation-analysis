# Step 5: Dashboard

**Goal:** give managers one place to see bookings, cancellations and guests.
**Tools:** Power BI (report)

## Pages

| Page | What it answers |
|---|---|
| Home Page | Provides the main navigation interface to access the Overview, Cancellation, and Age Groups dashboards. |
| Overview | How are both hotels performing? Displays total bookings, average lead time, average daily rate, global booking distribution, hotel type share, ADR trends, top countries, and customer types. |
| Cancellations | Who cancels, when, and what does it cost? Analyzes lost revenue, cancellation rate, cancelled lead time, cancellation trends by arrival date, market segments, deposit types, and cancellations by country. |
| Age Groups | How do different guest categories behave? Explores hotel type preferences, cancellation rates by guest category, meal plan distribution, total bookings, average ADR, and booking trends by guest category. |

## Design rules

- Colors: City Hotel slate, Resort Hotel bronze, cancellations red, revenue green.
- Revenue is estimated as ADR × nights on kept bookings; lost revenue is the same on canceled bookings.

## Files

- `images/`: screenshots of the Power BI report pages (Overview, Cancellations, Age of guest).
- `Hotel Booking modeling THE FINALE.pbix`: the Power BI file.
