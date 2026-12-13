# Step 7: Website (Revenue Command Center)

**Goal:** let a manager use the analysis without opening a notebook or a dashboard tool.
**Tools:** HTML, JavaScript and Chart.js. Everything runs in the browser; there is no server.
**Live link:** https://staysights.github.io/hotel-booking-cancellation-analysis/ 


## Views

| View | What it does |
|---|---|
| Story | A scroll-driven walk through the problem: 27.5% canceled, who cancels, when, and what it costs |
| Risk Lab | Describe a booking and get its cancellation probability, risk tier, the reasons, and a suggested action |
| What-If | Estimate the revenue recovered by 5 to 30% fewer cancellations, across the board or by targeting only High-risk bookings |
| Season Planner | Pick a hotel and a month for typical revenue, ADR and cancellations, with a forecast to December 2017 |
| Dashboard | The main charts with Year, Hotel and Month filters |

## How the model runs in the browser

The website uses a compact logistic regression with 14 inputs (ROC-AUC 0.78), so a person can type a booking by hand. The full model (ROC-AUC 0.81) is in step 6. We checked that the browser formula gives the same scores as scikit-learn (maximum difference below 1e-14 on 2,000 bookings).

## Run it

Open `index.html` in a browser. No installation is needed.

## Publish with GitHub Pages

GitHub Pages publishes from the repository root or from a `docs/` folder. Either:

1. Copy `index.html` to the repository root, or to a `docs/` folder, then
2. Go to **Settings > Pages**, choose the branch and the folder, and save.

The site appears at `https://staysights.github.io/hotel-booking-cancellation-analysis/`.

## Limits

The data is historical (2015–2017) and from two hotels, so the website is a decision-support demo, not a live booking system. Revenue is estimated as ADR × nights. Scenarios are upper bounds.

## Files

- `index.html`: the website (add it here).
