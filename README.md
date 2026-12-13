# AI Hotel Analysis: Predicting Hotel Booking Cancellations

DEPI Graduation Project · Professional Data Analyst · Executed by ITC 

**Live website (Revenue Command Center):** https://staysights.github.io/hotel-booking-cancellation-analysis/


## About the project

Hotels lose revenue when booked rooms are canceled. In the Hotel Booking Demand dataset, **27.5% of 87,223 bookings** (a City Hotel and a Resort Hotel, July 2015 to August 2017) were canceled. That is about **€11.5M of booked room revenue**, one third of the total. Hotels cannot tell which bookings will cancel or why.

We went from raw data to decisions in seven steps: cleaned the data in Python, answered business questions in SQL Server, modeled the data as a star schema, wrote DAX measures, built a dashboard, trained a model that scores each booking’s cancellation risk, and built a website where managers can use it.

## Key numbers

| | |
|---|---|
| Bookings analyzed | 87,223 (from 119,390 raw rows) |
| Cancellation rate | 27.5% (City 30.1%, Resort 23.5%) |
| Estimated room revenue of kept bookings | €22.97M (ADR × nights) |
| Revenue on canceled bookings (potential) | €11.48M |
| Cancellation risk by lead time | 8.4% when booked within 7 days, 39.7% when booked 180+ days ahead |
| Prediction model | ROC-AUC 0.81 on unseen Jan–Aug 2017 bookings |
| Risk tiers (actual cancel rate) | Low 17.5%, Medium 54.3%, High 75.7% |
| High-risk tier | 11% of bookings, about 25% of all cancellations |

Revenue is **estimated** as ADR × total nights. The dataset has no payment data.

## Dataset

- **Source:** Kaggle, *Hotel Booking Demand*: **[https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand]**
- **Paper:** Antonio, N., Almeida, A. & Nunes, L. (2019). Hotel booking demand datasets. *Data in Brief*, 22, 41–49.
- **Raw data:** 119,390 rows × 32 columns. Not stored in this repository; download it from Kaggle.
- **Cleaned data:** 87,223 rows × 35 columns, in [`data/hotel_bookings_cleaned.csv`](data/hotel_bookings_cleaned.csv).

## Repository structure

```
hotel-booking-cancellation-analysis/
├── README.md
├── data/                      cleaned dataset (the output of step 1)
├── steps/
│   ├── 01_cleaning_python/    Python cleaning notebook
│   ├── 02_sql_questions/      SQL Server import and business queries
│   ├── 03_modeling/           star schema (1 fact table + 6 dimensions)
│   ├── 04_dax/                DAX measures
│   ├── 05_dashboard/          dashboard pages, design guide, theme
│   ├── 06_ai_model/           cancellation prediction model
│   └── 07_website/            Revenue Command Center web app
└── docs/                      project booklet, infographic, presentation
```

## The steps

| Step | Folder | Tool | What we did | Output |
|---|---|---|---|---|
| 1 | [`01_cleaning_python`](steps/01_cleaning_python) | Python (pandas) | Removed duplicates and invalid rows, filled missing values, derived columns | Cleaned CSV |
| 2 | [`02_sql_questions`](steps/02_sql_questions) | SQL Server | Imported the cleaned data and answered six business questions | Query results |
| 3 | [`03_modeling`](steps/03_modeling) | Power BI | Built a star schema: Fact_Bookings plus six dimensions | Data model |
| 4 | [`04_dax`](steps/04_dax) | Power BI (DAX) | Wrote the measures for bookings, cancellations, ADR and nights | Measures |
| 5 | [`05_dashboard`](steps/05_dashboard) | Power BI, Mizantiq | Built the dashboard pages with shared filters | Dashboard |
| 6 | [`06_ai_model`](steps/06_ai_model) | Python (scikit-learn) | Trained and validated a cancellation risk model | Risk scores |
| 7 | [`07_website`](steps/07_website) | HTML, JavaScript | Built a web app: Story, Risk Lab, What-If, Season Planner | Live website |

Each folder has its own README that explains what we did and how.

## What we found

- **Cancellations concentrate in early, agency-sourced, first-time bookings.** Online travel agencies bring 59% of bookings and cancel 35% of them; direct bookings cancel 15%. First-time guests cancel 28.3% of the time, repeat guests 7.7%.
- **The City Hotel cancels more** (30.1% vs 23.5%), but the Resort earns more per booking (€416 vs €326) because guests stay longer.
- **Summer pays the bills.** Revenue peaks every July and August: €1.84M in August 2017 against €0.46M in January 2017. Jan–Aug 2017 revenue is 23% above the same months of 2016.
- **The model separates risk well.** On bookings it had never seen, 75.7% of High-risk bookings were canceled against 17.5% of Low-risk bookings.

## AI model in short

A logistic regression predicts the probability that a booking will be canceled. It was trained on arrivals before 2017 and tested on January to August 2017. We removed columns that leak the answer (reservation status, assigned room, parking spaces) and used a time-based split instead of a random one. Details and results: [`steps/06_ai_model`](steps/06_ai_model).

## How to reproduce

1. Download the raw dataset from Kaggle and run the notebook in `steps/01_cleaning_python` to produce the cleaned CSV (or use the one in `data/`).
2. Import the cleaned CSV into SQL Server as a table named `bookings` and run the queries in `steps/02_sql_questions`.
3. Open the Power BI file in `steps/05_dashboard` (model and DAX are described in steps 3 and 4).
4. Run the notebook in `steps/06_ai_model` on the cleaned CSV.
5. Open `steps/07_website/index.html` in a browser, or visit the live link above.

## Limitations

- No booking ID or guest ID: duplicates cannot be confirmed, and RFM or cohort analysis is impossible.
- No payment data (revenue is estimated) and no room capacity (we report occupied nights, not an occupancy rate).
- Only 26 months of history from two hotels (2015–2017), so the forecast is indicative.
- Rows with ADR = 0 (1,643), zero-night stays (591) and the Non Refund deposit group (94.7% cancel, 1,037 bookings) are unusual. We kept and flagged them.
- The model gives probabilities, tested on one future period. It supports decisions; it does not guarantee outcomes.


