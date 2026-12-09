# CommiLink-DS

CommiLink is a Flutter commission-work app. This repository also contains a Data
Science project on fair pay and trust in online freelancing, prepared in the
ASEAN Data Science Explorers format.

The research was conducted by **Francine Alvarez, Yasmin Ilagan, and Marc
Santiago**, 4th-year BS Computer Science students at BatStateU, for the
CommiLink app developed by the 3rd-year team (Banaag, Bituin, and Resaba).

## Flutter app

Install the Flutter SDK, then from the repository root run:

```bash
flutter pub get
flutter run
```

The app's Market Insights screen reads the bundled
[`insights.json`](ds/data/processed/insights.json) asset.

## Data Science project: Fair Pay, Trusted Teams

### Research questions and data

The project examines what kinds of online freelance work appear in Filipino
workers' online labour profiles, whether CommiLink's four categories and
₱50–₱50,000 price / 1–60 day delivery limits fit the available listings, and
what typical category prices and star ratings can say about trust. The project
addresses SDG 8, especially targets 8.3 and 8.5. Concerns about social-media
payment risks and CommiLink escrow are motivation, not findings measured by
these datasets.

| Dataset | Coverage and use |
|---|---|
| Online Labour Index (OLI) worker data, ILO and Oxford Internet Institute | Weighted sample of recently active platform profiles by country and occupation, June 2017–August 2024 (49,606 rows). Used to describe the occupation mix in the sample, not the national freelancer workforce. |
| Fiverr Gigs by Ahad690 (Hugging Face, CC BY 4.0) | 102,196 source rows; 1,325 records after deduplication, with category, prices and delivery days for three package tiers, ratings, and review counts. Used to examine advertised offers. |

Fiverr prices are converted using the BSP daily Philippine Peso per US Dollar
rate of **₱64.1090 per USD** (2026-12-04). The Fiverr source has no stable
listing ID: deduplication ignores `scraped_at` and `tags`, so the 1,325 rows
are operationally deduplicated records, not independently verified unique
listings. Only three are from Philippine sellers. Fiverr prices and delivery
times are advertised, not actual transaction outcomes.

OLI values are shares of a weighted sample, not worker counts. Only the
Philippines, Indonesia, and Malaysia have all six occupation rows on the latest
common date used (2024-08-01), so the comparison is not a complete ASEAN
picture.

### Method

The notebooks use Python, pandas, NumPy, and Matplotlib. The Fiverr pipeline in
[`ds/src/pipeline.py`](ds/src/pipeline.py):

1. Removes exact duplicate rows while ignoring capture date and tags, parses
   numeric fields, and records rows removed by each cleaning rule.
2. Maps Graphics & Design to Design, Programming & Tech to Programming, Video &
   Animation to Video, Writing & Translation to Writing, and all other
   categories to Other.
3. Summarizes prices and delivery by category and package tier, and calculates
   the share within CommiLink's price and delivery limits with denominators.
4. Calculates a Bayesian average rating, `(C·m + n·r) / (C + n)`, with `C = 20`
   and `m = 4.9033`, the mean rating among reviewed listings. Listings with no
   reviews are marked New.
5. Exports `insights.json`, which the Flutter screen loads as a bundled asset.

### Findings

- **OLI occupation mix:** Clerical and data-entry work is 14.13% of the
  Philippines' weighted sample, versus 3.13% in Indonesia and 2.42% in
  Malaysia. These are sample shares, not national workforce estimates.
- **Category coverage:** In the Fiverr records, Programming is 34.1%, Design
  14.4%, Writing 11.9%, Video 10.9%, and Other 28.7%. Data (193 records) and
  Digital Marketing (169) are the largest groups mapped to Other.
- **Price fit:** Basic package prices are within the ₱50–₱50,000 limit for
  93.6%–99.4% of available listings. Only 40.5% of sampled premium Programming
  packages are within the cap; the premium median is ₱63,788 (n = 425).
- **Ratings and trust:** Median rating is 4.9 stars and median review count is
  45. Sixty-nine records (5.2%) have no reviews. The review-weighted score
  smooths ratings but does not measure delivery reliability.
- **Delivery:** Median delivery is 3, 5, and 7 days for Basic, Standard, and
  Premium. All available Basic and Standard packages meet the 60-day limit;
  99.1% of available premium Programming packages meet the 1–60 day limit.

Research figures:

![Fiverr listings by CommiLink category](ds/reports/figures/01_category_share.png)
![Rating and trust-score distributions](ds/reports/figures/02_rating_vs_trust.png)
![Package prices by category and tier](ds/reports/figures/03_price_by_tier.png)
![Delivery days by package tier](ds/reports/figures/04_delivery_days.png)
![OLI occupation shares for the Philippines, Indonesia, and Malaysia](ds/reports/figures/05_oli_philippines_southeast_asia.png)
![Philippines OLI occupation mix](ds/reports/figures/06_oli_filipino_occupation_mix.png)

### Recommendations and limitations

The analysis recommends considering Admin & Data Entry and Data & Marketing
categories; reviewing the price cap by category, particularly for Programming;
showing typical price ranges; displaying review counts alongside ratings or
using a review-weighted score; and retaining the 60-day delivery limit.

The Fiverr data is a scraped sample deduplicated without a stable listing ID,
and does not show actual paid prices or delivery outcomes. OLI represents
weighted sample shares, not worker counts, and the available complete
occupation profiles cover only three countries. The trust score smooths star
ratings; it is not a measure of on-time delivery.

### Setup and reproduction

Install the DS dependencies and provide the raw Fiverr and OLI source files in
the locations configured in [`ds/src/config.py`](ds/src/config.py). Checksums
for source files are recorded in [`ds/data/raw_checksums.txt`](ds/data/raw_checksums.txt).
From the repository root:

```bash
pip install -r ds/requirements.txt
jupyter lab
```

Run [`ds/notebooks/01_fiverr_eda.ipynb`](ds/notebooks/01_fiverr_eda.ipynb)
and [`ds/notebooks/02_oli_eda.ipynb`](ds/notebooks/02_oli_eda.ipynb) top to
bottom to reproduce the analyses. The OLI source definition and interpretation
follow the supplied codebook and its linked methodology; the upstream source
for the supplied geography lookup has not been confirmed.

## References

- Ahad690, [Fiverr Gigs dataset](https://huggingface.co/datasets/Ahad690/fiverr-gigs), Hugging Face, CC BY 4.0.
- Bangko Sentral ng Pilipinas, [Daily Philippine Peso per US Dollar Rate](https://www.bsp.gov.ph/statistics/external/day99_data.aspx), 2026-12-04.
- Kässi, Stephany, and Lehdonvirta, [Online Labour Index worker data](https://doi.org/10.6084/m9.figshare.3761562), Figshare.
- Kässi, [Online Labour Index worker data codebook](https://ilabour.oii.ox.ac.uk/measuring-the-supply-of-digital-labour-how-the-oli-worker-supplement-is-constructed/); see also Kässi and Lehdonvirta (2018), *Technological Forecasting and Social Change*, 137, 241–248; and Stephany et al. (2021), *Big Data & Society*, 8, [arXiv:2105.09148](https://arxiv.org/abs/2105.09148).
- [Online Labour Observatory](https://onlinelabourobservatory.org/); United Nations, [SDG 8](https://sdgs.un.org/goals/goal8).
- CommiLink categories and limits: [`ds/src/config.py`](ds/src/config.py).
