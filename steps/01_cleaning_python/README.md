# Step 1: Cleaning with Python

**Goal:** turn the raw Kaggle file into a clean, analysis-ready table.
**Tool:** Python (pandas).
**Input:** raw `hotel_bookings.csv` (119,390 rows × 32 columns), downloaded from Kaggle.
**Output:** `../../data/hotel_bookings_cleaned.csv` (87,223 rows × 35 columns).

## What the notebook does

1. Loads the raw file and inspects types, missing values and ranges.
2. Removes exact duplicate rows.
3. Removes bookings with zero guests.
4. Removes invalid ADR values (one negative, one outlier of 5,400).
5. Fills missing values: country with "Unknown", agent and company with 0 (no agent or company), children with 0.
6. Derives `arrival_date`, `total_guests` and `total_nights`.
7. Saves the cleaned CSV.

## Cleaning log

| Issue | Rule | Rows |
|---|---|---|
| Exact duplicate bookings | Keep one copy | 31,994 |
| Bookings with zero guests | Removed | 166 |
| Invalid ADR | Removed | 2 |
| Other invalid records | Removed during validation | 5 |
| Missing country | Filled with "Unknown" | 447 |
| Missing agent / company | Filled with 0 | 12,138 / 81,986 |
| ADR = 0 / zero-night stays | Kept and flagged | 1,643 / 591 |

119,390 − 31,994 − 166 − 2 − 5 = **87,223 rows**.

## Decisions worth knowing

- **Duplicates matter a lot.** About 27% of raw rows are exact duplicates. Because the dataset has no booking ID we cannot prove they are errors, but keeping them would inflate the cancellation rate to 37.0% instead of 27.5%. We removed them and documented the effect.
- **ADR = 0 and zero-night rows are kept** and flagged (630 of the ADR = 0 rows are in the Complementary segment). Excluding them would change average ADR from 106.46 to 108.51.

## Files

- `cleaning.ipynb`: the cleaning notebook.
