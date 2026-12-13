# Data

- `hotel_bookings_cleaned.csv`: 87,223 rows × 35 columns, the output of step 1 (cleaning in Python).
- **Original source:** Kaggle, *Hotel Booking Demand* **[https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand]**. The raw file (119,390 rows × 32 columns) is not stored here. Download it from Kaggle if you want to re-run the cleaning.

## What is in the data

Bookings for a City Hotel (53,269) and a Resort Hotel (33,954) with arrival dates from 1 July 2015 to 31 August 2017. The columns cover the booking (lead time, dates, nights, room type), the guests (adults, children, babies, country, repeat guest), the commercial side (market segment, distribution channel, deposit type, customer type, ADR) and the status (`is_canceled`, reservation status).

Three columns were added during cleaning: `arrival_date`, `total_guests` and `total_nights`.

## What is not in the data

No booking ID, guest ID, payment record or room capacity.
