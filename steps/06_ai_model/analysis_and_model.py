"""Hotel bookings: statistical tests, revenue forecast and cancellation model.
Usage: python analysis_and_model.py hotel_bookings_cleaned.csv   (87,223 rows)"""
import sys, warnings, numpy as np, pandas as pd
from scipy.stats import chi2_contingency, mannwhitneyu
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import HistGradientBoostingClassifier
from sklearn.metrics import roc_auc_score, accuracy_score, precision_score, recall_score
from sklearn.inspection import permutation_importance
warnings.filterwarnings('ignore')
c = pd.read_csv(sys.argv[1] if len(sys.argv) > 1 else 'hotel_bookings_cleaned.csv'); c['arrival_date'] = pd.to_datetime(c.arrival_date)
c['rev'] = c.adr * c.total_nights

# 1) Hypothesis tests (chi-square for rates, Mann-Whitney for lead time); V = Cramer's V effect size
def chi(a, b):
    ct = pd.crosstab(a, b); x = chi2_contingency(ct); return x[1], np.sqrt(x[0] / (ct.values.sum() * (min(ct.shape) - 1)))
sub = c[c.market_segment.isin(['Online TA', 'Direct'])]
print('hotel x cancel      p,V =', chi(c.hotel, c.is_canceled))
print('Online TA vs Direct p,V =', chi(sub.market_segment, sub.is_canceled))
print('repeat x cancel     p,V =', chi(c.is_repeated_guest, c.is_canceled))
print('deposit x cancel    p,V =', chi(c.deposit_type, c.is_canceled))
print('lead time canceled vs kept (Mann-Whitney) p =', mannwhitneyu(c[c.is_canceled == 1].lead_time, c[c.is_canceled == 0].lead_time).pvalue)

# 2) Revenue forecast: same month last year x growth factor; backtest on Jun-Aug 2017
m = c[c.is_canceled == 0].groupby(c.arrival_date.dt.to_period('M')).rev.sum(); P = pd.Period
g5 = m['2017-01':'2017-05'].sum() / m['2016-01':'2016-05'].sum()
mape = np.mean([abs(m[P(x) - 12] * g5 - m[x]) / m[x] for x in ['2017-06', '2017-07', '2017-08']])
naive = np.mean([abs(m[P(x) - 12] - m[x]) / m[x] for x in ['2017-06', '2017-07', '2017-08']])
g8 = m['2017-01':'2017-08'].sum() / m['2016-01':'2016-08'].sum()
fc = {x: round(m[P(x) - 12] * g8) for x in ['2017-09', '2017-10', '2017-11', '2017-12']}
print(f'forecast growth {g8:.2f} | backtest MAPE {mape:.1%} vs seasonal-naive {naive:.1%} | Sep-Dec 2017 {fc} total {sum(fc.values()):,}')

# 3) Cancellation model - time-based split, leakage columns excluded
top = c.country.value_counts().head(10).index; c['country_g'] = np.where(c.country.isin(top), c.country, 'Other')
cat = ['hotel', 'arrival_date_month', 'market_segment', 'distribution_channel', 'deposit_type', 'customer_type', 'meal', 'reserved_room_type', 'country_g']
num = ['lead_time', 'total_nights', 'adults', 'children', 'babies', 'is_repeated_guest', 'previous_cancellations',
       'previous_bookings_not_canceled', 'booking_changes', 'days_in_waiting_list', 'adr', 'total_of_special_requests']
# NOT used (leakage / not known at booking time): reservation_status, reservation_status_date, assigned_room_type, required_car_parking_spaces, agent, company
tr, te = c[c.arrival_date < '2017-01-01'], c[c.arrival_date >= '2017-01-01']
print(f'train {len(tr):,} (cancel {tr.is_canceled.mean():.1%}) | test {len(te):,} (cancel {te.is_canceled.mean():.1%}) | baseline accuracy {1 - te.is_canceled.mean():.1%}')
pre = lambda: ColumnTransformer([('c', OneHotEncoder(handle_unknown='ignore', sparse_output=False), cat), ('n', StandardScaler(), num)])
for name, mdl in [('Logistic Regression', LogisticRegression(max_iter=1000)),
                  ('Gradient Boosting', HistGradientBoostingClassifier(max_iter=250, learning_rate=.08, random_state=1))]:
    p = Pipeline([('p', pre()), ('m', mdl)]).fit(tr[cat + num], tr.is_canceled)
    pr = p.predict_proba(te[cat + num])[:, 1]; yh = (pr >= .5).astype(int)
    print(f'{name}: AUC {roc_auc_score(te.is_canceled, pr):.3f} acc {accuracy_score(te.is_canceled, yh):.3f} '
          f'precision {precision_score(te.is_canceled, yh):.3f} recall {recall_score(te.is_canceled, yh):.3f}')
s = te.sample(9000, random_state=1)
imp = pd.Series(permutation_importance(p, s[cat + num], s.is_canceled, scoring='roc_auc', n_repeats=3, random_state=1, n_jobs=-1).importances_mean, index=cat + num)
print('Permutation importance (AUC drop):', imp.sort_values(ascending=False).head(8).round(3).to_dict())
te = te.assign(risk=pr, tier=pd.cut(pr, [0, .3, .6, 1], labels=['Low', 'Medium', 'High'], include_lowest=True))
print(te.groupby('tier', observed=True).agg(bookings=('risk', 'size'), actual_cancel_rate=('is_canceled', 'mean')).round(3))
