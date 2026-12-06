# Data (Member A)

**Source and date**
- SPX index options (S&P 500), Cboe delayed quote table, closing quotes of **Friday 4 December 2026** (page time 16:14:59 ET). Spot S0 = 7297.07.
- SPX chosen because the options are European and cash-settled (our pricers are European), very liquid, with weekly expiries, so the short maturities where roughness matters are well covered. It is also the data set used by Bayer, Friz & Gatheral (2016).
- Only **SPXW** (PM-settled) contracts, so every option settles on the closing level.
- Raw file `data/spx_20261204.csv` is never edited. Every filter is in `run/load_market.m`, and `run/make_market.m` rebuilds `data/market.mat` from it.

**Expiries**
- 7 expiries chosen by target days to expiry (7, 14, 27, 42, 77, 105, 133): 11 Dec, 18 Dec, 31 Dec 2026, 15 Jan, 19 Feb, 19 Mar, 16 Apr 2027. T = calendar days / 365.
- Reasons: nothing shorter than one week (noisy quotes), many short maturities to estimate the skew power law, roughly log-spaced, liquid standard dates, capped at about 4 months.
- The planned 8th expiry (18 Jun 2027) does not exist: it is a market holiday (Juneteenth observed). It was dropped instead of replaced or imputed.

**Rates and forwards**
- Discount factor D = exp(-rT) with r from the 3-month T-bill (FRED DTB3 = 4.22%, 3 Dec 2026, latest available), converted from discount basis: r = -(365/91) ln(1 - d·91/360) = 4.30%.
- Forward F from put-call parity, F = K + (C - P)/D, median over the 20 strikes nearest S0. No dividend data needed.
- Parity regression also gives D, but at 1 to 4 weeks the slope is too noisy (implied rates 0% to 8%), so it is used as a check only.
- Sanity checks pass: 0.98 < D < 1, F within 1.3% of S0 for every expiry.

**Cleaning (counts)**
| Step | Options left | Removed |
|---|---|---|
| SPXW quotes in the 7 expiries (calls + puts) | 5200 | |
| 1. bid > 0 and (ask - bid)/mid <= 30% | 4782 | 418 |
| 2. out-of-the-money only (puts K < F, calls K >= F) | 2182 | 2600 |
| 3. -2.5 <= z <= 1.5, z = ln(K/F)/(σ_ATM √T), and 0.8 <= K/S0 <= 1.1 | 1353 | 829 |
| 4. thin to 15 strikes per expiry, evenly spaced in k | 105 | 1248 |
| 5. implied vol solved (Black formula, fzero) | 105 | 0 |

- Prices are mids (bid + ask)/2, never the last trade.
- Why only 105: neighbouring strikes carry almost the same information (the smile is smooth), ITM options duplicate OTM ones through parity, and rough Bergomi Monte Carlo calibration cost grows with the number of options. Each model has only 4 to 5 parameters.

**Split and initial variance**
- Calibration set: 4 expiries with T >= 30 days (60 options). Test set: 3 expiries of 7, 14 and 27 days (45 options), priced with the calibrated parameters and never refitted.
- ξ0 = v0 = 30-day ATM implied variance: total variance w(T) = σ_ATM(T)² T, interpolated linearly in T at 30/365. ξ0 = 0.0292 (ATM vol 17.1%). Used by all three models.

**Market findings**
- Every expiry shows a strong negative skew: IV ranges from about 30% (deep OTM puts) to about 13% (OTM calls).
- ATM skew ψ(T) (slope of IV vs k through the 5 strikes nearest k = 0) falls from -1.54 at 1 week to -0.58 at 4 months.
- Power-law fit |ψ(T)| ≈ c T^α gives **α ≈ -0.35**, so H = α + 1/2 ≈ 0.15. That is in the range reported for SPX in the rough-volatility literature (H ≈ 0.05 to 0.15). Heston would predict a skew that flattens to a constant as T → 0.
