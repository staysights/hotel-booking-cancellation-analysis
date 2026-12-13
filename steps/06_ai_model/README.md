# Step 6: AI model (cancellation risk)

**Goal:** estimate, for each booking, the probability that it will be canceled, so a hotel can act before the guest cancels.
**Tool:** Python (scikit-learn).
**Data:** `../../data/hotel_bookings_cleaned.csv`.

## Approach

- **Target:** `is_canceled` (0 or 1).
- **Model:** logistic regression. We compared it with a decision tree and a random forest in the first version; the logistic regression was the most useful and the easiest to explain.
- **Split:** trained on arrivals before 2017 (55,591 bookings), tested on January to August 2017 (31,632 bookings the model never saw). A time-based split is more honest than a random one, because a real hotel predicts future bookings.
- **Inputs:** lead time, nights, ADR, deposit type, market segment, country, customer type, arrival week and month, special requests, booking changes, previous cancellations, agent (573 columns after one-hot encoding).
- **Removed to avoid leakage:** reservation status and date, assigned room type, parking spaces, company.

## What we fixed from the first version

| Issue in the first version | Fix |
|---|---|
| Only accuracy was reported | Added the baseline (always "kept" = 68.1% on the test period), ROC-AUC, precision and recall |
| Random forest looked fine on accuracy but found only 4% of cancellations | Not used as the final model |
| Assigned room type and parking spaces leaked the answer (AUC 0.863 vs 0.833 without them) | Removed |
| Random split | Time-based split |
| Trained on a different cleaning than the rest of the project | Trained on the cleaned CSV (87,223 rows) |

## Results (test: Jan–Aug 2017)

| Metric | Value |
|---|---|
| ROC-AUC | 0.81 |
| Accuracy at threshold 0.5 (baseline 68.1%) | 75.1% |
| Precision / recall at 0.5 | 71.0% / 37.4% |
| Precision / recall at 0.4 | 66.4% / 50.3% |

| Risk tier | Bookings | Actually canceled |
|---|---|---|
| Low (probability below 0.3) | 21,174 | 17.5% |
| Medium (0.3 to 0.6) | 7,082 | 54.3% |
| High (0.6 and above) | 3,376 | 75.7% |

The High tier is 11% of bookings but holds about 25% of all cancellations, so action can be targeted.

**What raises the risk:** booking from Portugal, a later arrival week, a long lead time, previous cancellations, a non-refundable deposit. **What lowers it:** special requests, previous kept bookings, booking changes.

## Other analyses in this folder

`analysis_and_model.py` also runs the statistical tests (chi-square and Mann–Whitney) and a revenue forecast. The forecast uses the same month of the previous year times a growth factor of 1.23; on June to August 2017 its error was 12.3% (MAPE) against 15.0% for a plain seasonal forecast. With only 26 months of history it is indicative.

## Files

- `hotel_bookings_ml_original.ipynb`: the team’s first notebook.
- `hotel_bookings_ml_fixed.ipynb`: the corrected version (use this one).
- `analysis_and_model.py`: statistical tests, forecast and a comparison model.

## Limits

The model gives probabilities, not certainties, and was tested on one future period of two hotels. Use it to prioritize bookings, not to decide about a single guest.
