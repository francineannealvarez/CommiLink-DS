<div align="center">

<img src="assets/images/Mark.svg" alt="CommiLink" width="72">

# CommiLink Data Science

**What can online-work data tell us about fair prices, delivery times, and the kinds of work Filipino freelancers do?**

<img alt="Python 3.9+" src="https://img.shields.io/badge/Python-3.9%2B-650C2C?logo=python&logoColor=white">
<img alt="Jupyter notebooks" src="https://img.shields.io/badge/Jupyter-notebooks-650C2C?logo=jupyter&logoColor=white">
<img alt="pandas and NumPy" src="https://img.shields.io/badge/data-pandas%20%7C%20NumPy-650C2C">
<img alt="Matplotlib" src="https://img.shields.io/badge/visualization-Matplotlib-EFB988">
<img alt="Flutter" src="https://img.shields.io/badge/app-Flutter-EFB988?logo=flutter&logoColor=white">

[Summary](#project-summary) · [Background](#background-the-commilink-app) · [Research](#problem-statement-and-objectives) · [Data](#datasets-and-sources) · [Method](#data-preparation-and-methodology) · [Findings](#findings-and-visualizations) · [Recommendations](#recommendations) · [App](#market-insights-in-the-flutter-app) · [Reproduce](#reproduce-the-analysis) · [Outputs](#outputs-and-data-dictionary) · [Limitations](#limitations) · [Structure](#project-structure) · [References](#references) · [About](#about-the-base-app)

</div>

This Data Science project was prepared in the **ASEAN Data Science Explorers (DSE)** format for CommiLink, a freelance commission app created by a 3rd-year Application Development team.

| | |
|---|---|
| **Team** | Francine Anne Alvarez, Yasmin Ivy Ilagan, and Marc Stephen Santiago |
| **Course** | 4th-year BS Computer Science, Batangas State University |
| **Partner project** | CommiLink, developed by the 3rd-year team (Banaag, Bituin, and Resaba) |
| **Video** | Coming soon |

<br>

## Project summary

**Fair Pay, Trusted Teams** examines the kinds of work represented in online labour data and the prices, delivery times, and rating information offered in a sample of Fiverr listings. The analysis asks how CommiLink's four service categories and its ₱50–₱50,000 price and 1–60 day delivery limits compare with those listings, and what the data can and cannot tell us about typical prices and trust.

The project has two distinct data perspectives:

- **Online Labour Index (OLI) worker data** describes the occupation mix in a weighted sample of recently active online worker profiles. It is not a count of the national workforce.
- **Fiverr Gigs** describes advertised categories, package prices, delivery times, ratings, and review counts in a scraped listing dataset. It is not a sample of actual transactions or Philippine-market prices.

The Fiverr analysis produces [`ds/data/processed/insights.json`](ds/data/processed/insights.json), which the Flutter app bundles for its Market Insights screen.

## Background: the CommiLink app

CommiLink is a Flutter and Supabase app for commissioning freelance work, with escrow payments, orders, chat, and a wallet. It was built by a 3rd-year Application Development team. This Data Science project uses its four service categories and price and delivery limits as a product context; it does not measure the app's payment outcomes or the effectiveness of escrow.

## Problem statement and objectives

Online freelancing is an important source of work for many Filipinos. Work arranged through social media and chat can involve uncertainty about fair prices, trust, and payment. Those concerns motivate this project, but the datasets analyzed here do not measure the scale of social-media freelancing, payment disputes, or CommiLink's escrow performance.

The analysis addresses three questions:

1. What kinds of work appear in the Filipino occupation mix represented by OLI?
2. How well do CommiLink's four categories and its **₱50–₱50,000** price and **1–60 day** delivery limits fit the observed Fiverr listing sample?
3. What typical package prices and rating/review information appear in that sample?

This work relates to **SDG 8: Decent Work and Economic Growth**, particularly targets 8.3 and 8.5. The recommendations below are product considerations based on these descriptive findings, not causal conclusions.

## Datasets and sources

| Dataset | Contents and coverage | Use and important caveat |
|---|---|---|
| **Fiverr Gigs**, by Ahad690 (Hugging Face, CC BY 4.0) | 102,196 source rows and 18 fields in the snapshot used; listing category, subcategory, title, seller metadata, three package tiers, prices, delivery days, rating, and review count. | Used for category shares, price and delivery summaries, and review-weighted rating analysis. After the documented cleaning, 1,325 records remained. There is no stable listing ID, and the records are not independently verified unique services. |
| **Online Labour Index worker data**, from the ILO and Oxford Internet Institute | 49,606 rows across 87 observation dates from 2017-06-01 through 2024-08-01; timestamp, country, occupation, and weighted `num_workers`. | Used to describe occupation shares within the weighted sample. `num_workers` supports relative-share analysis, not worker headcounts. |
| **OLI geography reference** | Project-supplied country, continent, and subregion mapping. | Used to select the exact `Southeast Asia` subregion label. It does not define ASEAN membership, and its upstream publisher/release has not been confirmed. |
| **OLI worker-data codebook** | Project-supplied documentation for the worker-data fields and sampling interpretation. | Used to guide the interpretation and validation of the OLI data. The codebook marks `num_projects` as deprecated. |

The OLI worker-data source covers profiles from Guru, Freelancer.com (from January 2019), PeoplePerHour, and Fiverr (until January 2018). Upwork is not represented in this dataset.

The raw dataset files are **not included in this checkout**. Their expected names and SHA-256 checksums are listed in [`ds/data/raw_checksums.txt`](ds/data/raw_checksums.txt). The Fiverr snapshot used was `fiverr_gigs_2026-12-08.parquet`; the OLI snapshot was `monthly_wcd_2024-09-02.txt`. The OLI geography and codebook inputs are also listed there.

### Data preparation

#### Fiverr listings

The pipeline in [`ds/src/pipeline.py`](ds/src/pipeline.py) reads `.parquet`, `.csv`, and `.jsonl` files from the configured Fiverr input directory. It then:

1. Trims whitespace from category, subcategory, title, seller-level, seller-country, and currency fields, and parses rating, review-count, price, and delivery fields as numeric values.
2. Removes records when all remaining available fields match, excluding `scraped_at` and `tags`. Repeated captures with matching values in those remaining fields are treated as the same record. This is a practical deduplication rule, not a substitute for a source listing ID.
3. Keeps USD listings. Missing currency values are treated as USD by the pipeline.
4. Requires a positive Basic price and Basic delivery time.
5. Maps Fiverr's top-level categories to CommiLink's four categories; all unmatched categories become `Other`.
6. Converts all package prices to PHP using the BSP reference rate of **₱64.1090 per USD** (bulletin dated 2026-12-04), configured in [`ds/src/config.py`](ds/src/config.py).

Every filtering step is recorded in the notebook's audit table. In the analyzed snapshot, deduplication removed **100,871 rows (98.7%)**, leaving **1,325**. The non-USD and invalid/missing Basic price or delivery checks each removed zero additional rows. Missing values remain for some higher-tier fields and are excluded from summaries that require those values.

In the raw Fiverr snapshot, `seller_level` was missing for 5,119 rows, `seller_country` for 38, and each of `standard_price`, `premium_price`, `standard_delivery_days`, and `premium_delivery_days` for 4,690 rows. Only **3 of the 1,325** cleaned records identify the seller country as PH.

#### OLI worker data

The main OLI notebook, [`ds/notebooks/02_oli_eda.ipynb`](ds/notebooks/02_oli_eda.ipynb), reads the worker data, codebook, and geography mapping. It parses the documented date and numeric measure, validates required columns, missing values, numeric validity, duplicate date-country-occupation keys, and non-negative weighted values. Country and occupation labels are kept as supplied; no records are filtered out during this preparation.

The regional comparison uses an exact-name join to the geography file and its `Southeast Asia` subregion label. A missing occupation row is treated as **unreported**, not as zero. The cross-country chart includes only countries with all six occupation rows on the selected common date.

## Data preparation and methodology

### Category mapping and listing summaries

The mapping in [`ds/src/categories.py`](ds/src/categories.py) is:

| Fiverr top-level category | CommiLink category |
|---|---|
| Graphics & Design | Design |
| Programming & Tech | Programming |
| Video & Animation | Video |
| Writing & Translation | Writing |
| All other categories | Other |

For each category and package tier, the pipeline calculates the number of non-null prices and the 25th percentile, median, and 75th percentile in PHP. Median delivery days are calculated from available delivery values. The share-of-listings denominator is all 1,325 cleaned records.

For price and delivery limit checks, a package is included only when both its price and delivery value are available. The analysis reports the denominator for each category and tier rather than treating missing higher-tier values as failures.

### Ratings and trust

The analysis compares raw star ratings with a Bayesian average:

`trust = (C × m + n × r) / (C + n)`

Here, `r` is a listing's rating, `n` is its review count, `m` is the mean rating among reviewed listings (**4.9033**), and `C` is a prior weight of **20**. Ratings with fewer reviews are pulled toward the reviewed-listing mean. Listings with no reviews receive the prior score in the per-listing calculation and are marked `New`; however, they are excluded from the category-level `median_trust` aggregate. This is a smoothing method, not a probability of reliability or an observed delivery outcome.

### OLI shares and denominators

For each country on a given date, an occupation share is:

`100 × occupation num_workers / sum(num_workers across the country's observed occupation rows)`

The OLI values are weighted sample units. The denominator is therefore a sum of observed weighted values, not the number of people in a country. For the regional comparison, only profiles with all six occupation rows are charted. The notebook chooses the latest common observation date for the Philippines and countries mapped to the `Southeast Asia` subregion.

## Findings and visualizations

The Fiverr figures below come from the cleaned 1,325-record snapshot. Prices are **advertised listing prices**, not amounts paid.

### 1. Occupation mix in the OLI sample

On the latest common date, **2024-08-01**, the complete six-occupation profiles for the Philippines, Indonesia, and Malaysia show the following within-country weighted shares:

| Occupation | Philippines | Indonesia | Malaysia |
|---|---:|---:|---:|
| Creative and multimedia | 52.64% | 77.97% | 61.58% |
| Software development and technology | 23.72% | 16.68% | 29.47% |
| **Clerical and data entry** | **14.13%** | 3.13% | 2.42% |
| Sales and marketing support | 5.20% | 0.40% | 2.72% |
| Professional services | 2.71% | 0.59% | 0.41% |
| Writing and translation | 1.62% | 1.23% | 3.41% |

Clerical and data-entry work accounts for **14.13%** of the Philippines' weighted sample, compared with **3.13%** in Indonesia and **2.42%** in Malaysia. The denominator for the Philippines-only chart is **130,860.066 weighted units**, not a count of people. Relative to the simple, unweighted mean of the Indonesia and Malaysia complete profiles, the Philippines has a **+11.36 percentage-point** difference in clerical and data entry and a **−17.14 percentage-point** difference in creative and multimedia.

<p align="center">
  <img src="ds/reports/figures/05_oli_philippines_southeast_asia.png" alt="Weighted OLI occupation shares for the Philippines, Indonesia, and Malaysia on 2024-08-01" width="820">
</p>
<p align="center"><em>Only complete six-occupation profiles are compared. These are sample shares, not national workforce estimates.</em></p>

<p align="center">
  <img src="ds/reports/figures/06_oli_filipino_occupation_mix.png" alt="Philippines occupation mix within its weighted OLI sample on 2024-08-01" width="820">
</p>
<p align="center"><em>Philippines-only occupation shares; denominator: 130,860.066 weighted units.</em></p>

### 2. Listing category coverage

Programming is the largest mapped category (**34.11%**, 452 listings). **Other** accounts for **28.68%** (380 listings); Data (193) and Digital Marketing (169) are its largest original groups. Together, the four named CommiLink categories account for 71.3% of the cleaned sample.

<p align="center">
  <img src="ds/reports/figures/01_category_share.png" alt="Fiverr listing shares across CommiLink categories" width="820">
</p>
<p align="center"><em>Denominator: all 1,325 cleaned records. “Other” contains unmapped categories.</em></p>

### 3. Package prices and the price limit

Median prices in PHP and the number of available prices (`n`) are:

| Category | Share of listings | Basic median (n) | Standard median (n) | Premium median (n) |
|---|---:|---:|---:|---:|
| Design | 14.42% | ₱2,244 (191) | ₱6,090 (180) | ₱9,777 (180) |
| Other | 28.68% | ₱2,564 (380) | ₱7,693 (361) | ₱14,104 (361) |
| Programming | 34.11% | ₱6,411 (452) | ₱28,849 (425) | **₱63,788 (425)** |
| Video | 10.87% | ₱3,366 (144) | ₱12,501 (144) | ₱19,233 (144) |
| Writing | 11.92% | ₱4,488 (158) | ₱7,693 (155) | ₱10,899 (155) |

The 25th-to-75th percentile price ranges are included in `insights.json` and displayed by the app. **93.6%–99.4%** of available Basic packages fall within CommiLink's ₱50–₱50,000 limits. For Premium Programming packages, **40.5%** are within the ₱50,000 cap, meaning approximately **59.5%** exceed it (n = 425).

<p align="center">
  <img src="ds/reports/figures/03_price_by_tier.png" alt="Basic, Standard, and Premium prices by category on a logarithmic PHP scale" width="900">
</p>
<p align="center"><em>Dashed lines mark ₱50 and ₱50,000; boxplot outliers are hidden.</em></p>

### 4. Rating and review information

The median raw rating is **4.9 stars**, and the median review count is **45**. **69 listings (5.2%)** have no reviews and are marked `New`. One listing has a nonzero rating despite a zero review count; the source does not establish what that combination means. Category median trust scores in the generated output are **4.93 for Programming** and **4.90** for Design, Other, Video, and Writing.

<p align="center">
  <img src="ds/reports/figures/02_rating_vs_trust.png" alt="Star-rating and Bayesian trust-score distributions" width="900">
</p>
<p align="center"><em>For 1,325 cleaned listings; the Bayesian score uses C = 20 and prior mean 4.9033.</em></p>

### 5. Delivery times

Median delivery days by category and tier are:

| Category | Basic | Standard | Premium |
|---|---:|---:|---:|
| Design | 2 | 3 | 5 |
| Other | 2 | 4 | 7 |
| Programming | 3 | 7 | 14 |
| Video | 3 | 5 | 7 |
| Writing | 2 | 3 | 4 |

Across the sample, median delivery is **3, 5, and 7 days** for Basic, Standard, and Premium. All available Basic and Standard packages fit the 60-day limit. **99.1%** of available Premium Programming packages and **100%** of available packages in each other category meet the 1–60 day limit. Limit percentages use records with both price and delivery data available for that tier.

<p align="center">
  <img src="ds/reports/figures/04_delivery_days.png" alt="Delivery days by package tier" width="820">
</p>
<p align="center"><em>The dashed line marks 60 days; boxplot outliers are hidden.</em></p>

## Recommendations

These are recommendations for CommiLink based on the descriptive findings, not results measured by the datasets:

1. **Consider categories for Admin & Data Entry and Data & Marketing.** Clerical/data-entry work is a notable share of the Philippines' OLI sample, while Data and Digital Marketing are the largest Fiverr groups mapped to Other.
2. **Review price limits by category and tier.** Premium Programming prices frequently exceed the current cap; a single cap may not fit every category.
3. **Show typical price ranges.** The 25th-to-75th percentile summaries can give freelancers and clients context when setting or evaluating a price.
4. **Show review counts alongside star ratings, or use a review-weighted score.** Ratings alone vary little in this sample, and the review count gives useful context.
5. **Keep the 60-day delivery limit.** The available listing sample indicates that most packages, including 99.1% of available Premium Programming packages, fall within it.

The category recommendations also call for aligning the service-posting form with the database's accepted categories; confirm the current app/schema before changing either.

## Market Insights in the Flutter app

The analysis output connects to the app through a bundled asset, not a remote service:

```mermaid
flowchart LR
    A["Fiverr source data"] --> B["ds/src/pipeline.py<br>clean and summarize"]
    B --> C["ds/data/processed/insights.json"]
    C --> D["pubspec.yaml<br>Flutter asset"]
    D --> E["insights_loader.dart<br>rootBundle"]
    E --> F["MarketInsightsScreen"]
```

- [`ds/src/pipeline.py`](ds/src/pipeline.py) builds and exports the category and tier summaries to `ds/data/processed/insights.json`.
- [`pubspec.yaml`](pubspec.yaml) registers the JSON file as a Flutter asset.
- [`lib/services/insights_loader.dart`](lib/services/insights_loader.dart) loads the bundled file with `rootBundle` and parses it into the standalone models in [`lib/models/market_insights.dart`](lib/models/market_insights.dart).
- [`lib/screens/market_insights_screen.dart`](lib/screens/market_insights_screen.dart) displays category selection, each category's record count, share and median weighted rating, price ranges and median delivery days per package tier, a flag where a tier goes past CommiLink's ₱50,000 cap, listing shares, and the source details. [`lib/widgets/app_drawer.dart`](lib/widgets/app_drawer.dart) adds the Market Insights navigation item.

This means the screen can display the checked-in JSON asset without requiring a network connection. The generated JSON also contains new-listing counts; that field is a research output and is not displayed by this screen.

To open the screen without signing in to CommiLink:

```bash
flutter pub get
flutter run -t lib/commilink_demo.dart
```

## Reproduce the analysis

### 1. Prepare the input data

Install Python 3.9 or later. Download the Fiverr Gigs snapshot from the [dataset page](https://huggingface.co/datasets/Ahad690/fiverr-gigs) and the OLI worker data from [Figshare](https://doi.org/10.6084/m9.figshare.3761562). Add the OLI codebook and project-supplied geography reference. Place each source in the raw-data location configured by [`ds/src/config.py`](ds/src/config.py); compare downloaded files with [`ds/data/raw_checksums.txt`](ds/data/raw_checksums.txt).

The raw data files are not included in this repository. In particular, the upstream source and release details for the supplied geography reference have not been confirmed; see [Limitations](#limitations).

### 2. Install dependencies

From the repository root:

```bash
python -m venv .venv
```

Activate the environment, then install the DS-only requirements and launch JupyterLab:

```bash
# Windows PowerShell
.venv\Scripts\Activate.ps1

# macOS/Linux
source .venv/bin/activate

pip install -r ds/requirements.txt
jupyter lab
```

### 3. Run the notebooks

Run [`ds/notebooks/01_fiverr_eda.ipynb`](ds/notebooks/01_fiverr_eda.ipynb) and [`ds/notebooks/02_oli_eda.ipynb`](ds/notebooks/02_oli_eda.ipynb) from top to bottom. The Fiverr notebook produces the category, price, rating/trust, and delivery figures and writes `insights.json`; the OLI notebook produces the two current occupation-share figures.

[`ds/notebooks/02_oli_philippines.ipynb`](ds/notebooks/02_oli_philippines.ipynb) is an earlier exploratory notebook retained with the research materials. Its inline findings are marked “check the numbers after running,” and its broader regional framing is not used as the current OLI result summarized above.

## Outputs and data dictionary

### Tracked research outputs

| Output | Contents |
|---|---|
| [`ds/data/processed/insights.json`](ds/data/processed/insights.json) | Generated category shares, listing counts, price percentiles, median delivery days, category median trust, and new-listing counts. Used by the Flutter app. |
| [`ds/reports/figures/01_category_share.png`](ds/reports/figures/01_category_share.png) | Fiverr records by mapped category. |
| [`ds/reports/figures/02_rating_vs_trust.png`](ds/reports/figures/02_rating_vs_trust.png) | Raw ratings and Bayesian trust scores. |
| [`ds/reports/figures/03_price_by_tier.png`](ds/reports/figures/03_price_by_tier.png) | Package prices by category and tier. |
| [`ds/reports/figures/04_delivery_days.png`](ds/reports/figures/04_delivery_days.png) | Delivery days by tier. |
| [`ds/reports/figures/05_oli_philippines_southeast_asia.png`](ds/reports/figures/05_oli_philippines_southeast_asia.png) | OLI occupation shares for complete profiles among the reference-mapped Southeast Asia countries. |
| [`ds/reports/figures/06_oli_filipino_occupation_mix.png`](ds/reports/figures/06_oli_filipino_occupation_mix.png) | Philippines OLI occupation shares. |

The earlier exploratory notebook also produced [`05_oli_asean_share.png`](ds/reports/figures/05_oli_asean_share.png) and [`06_oli_ph_occupation_mix.png`](ds/reports/figures/06_oli_ph_occupation_mix.png). They are retained as research artifacts, but their earlier regional framing is not the basis for the current OLI findings in this README.

### `insights.json` fields

| Field | Meaning |
|---|---|
| `generated` | Date the pipeline generated the summary. |
| `usd_to_php`, `usd_to_php_source` | Applied USD-to-PHP conversion rate and its source description. |
| `total_listings` | Number of cleaned Fiverr records used in the category shares. |
| `categories` | Map from mapped category name to its summary. |
| `categories.<name>.share_of_listings` | Category share as a fraction from 0 to 1; denominator is `total_listings`. |
| `categories.<name>.listings` | Number of cleaned records in the category. |
| `categories.<name>.tiers.<tier>.n` | Number of non-null prices for that tier; it is a price count. |
| `categories.<name>.tiers.<tier>.price_php.p25`, `.median`, `.p75` | 25th percentile, median, and 75th percentile of advertised prices in PHP. |
| `categories.<name>.tiers.<tier>.delivery_days_median` | Median available delivery time in days for that category and tier. |
| `categories.<name>.median_trust` | Median Bayesian trust score for reviewed listings only (`is_new == false`); zero-review listings are excluded from this aggregate. |
| `categories.<name>.new_listings` | Number of listings with no reviews, marked `New`. |

The JSON contains one category entry for each of Design, Other, Programming, Video, and Writing. For a tier, the price count and the delivery median are based on their respective available values; the `n` field specifically counts non-null prices.

## Limitations

- **Fiverr is a scraped snapshot.** It has no stable listing ID, so deduplication cannot verify unique source listings. Advertised prices and delivery times are not actual transaction outcomes.
- **The sample is not a Philippine market survey.** Only three cleaned records identify sellers in the Philippines.
- **OLI is weighted sample data.** Its values support relative shares, not absolute worker counts or national workforce size. The file ends on 2024-08-01, and collection schedules have gaps.
- **The regional comparison is limited.** The geography reference has a `Southeast Asia` subregion label but no ASEAN-membership field. Cambodia and Thailand have five of six occupation rows on the selected date, and Laos has one; these missing rows are not assumed to be zero. The chart includes only Indonesia, Malaysia, and the Philippines, whose six occupation rows are present.
- **Occupation labels are inferred.** The supplied documentation does not provide a detailed crosswalk or definitions for each occupation label. `num_projects` is deprecated and absent from the source file.
- **Trust is only a rating adjustment.** The Bayesian score smooths star ratings based on review count; it has not been validated against delivery reliability. The meaning of the one nonzero rating paired with zero reviews is unclear.
- **The geography reference source is unconfirmed.** The supplied file has no recorded upstream publisher/release details, so the exact regional mapping cannot be independently attributed from the project materials.

## Project structure

```text
.
├── assets/
│   └── images/Mark.svg
├── ds/
│   ├── data/
│   │   ├── processed/insights.json
│   │   └── raw_checksums.txt
│   ├── notebooks/
│   │   ├── 01_fiverr_eda.ipynb
│   │   ├── 02_oli_eda.ipynb
│   │   ├── 02_oli_philippines.ipynb       earlier exploratory analysis
│   │   └── archive_upwork/                 archived research notebook
│   ├── reports/figures/                    analysis visualizations
│   ├── requirements.txt
│   └── src/
│       ├── categories.py
│       ├── config.py
│       └── pipeline.py
├── lib/
│   ├── models/market_insights.dart
│   ├── screens/market_insights_screen.dart
│   ├── services/insights_loader.dart
│   └── widgets/app_drawer.dart
└── pubspec.yaml
```

## References

1. Ahad690. *Fiverr Gigs* [Dataset]. Hugging Face, CC BY 4.0. [Dataset page](https://huggingface.co/datasets/Ahad690/fiverr-gigs). Snapshot used: `fiverr_gigs_2026-12-08.parquet`, downloaded 2026-12-08.
2. Bangko Sentral ng Pilipinas. *Daily Philippine Peso per US Dollar Rate*, 2026-12-04: ₱64.1090 per USD. [Exchange-rate data](https://www.bsp.gov.ph/statistics/external/day99_data.aspx).
3. Kässi, O., Stephany, F., and Lehdonvirta, V. *Online Labour Index worker data* [Dataset]. Figshare. [https://doi.org/10.6084/m9.figshare.3761562](https://doi.org/10.6084/m9.figshare.3761562). Snapshot used: `monthly_wcd_2024-09-02.txt`, observations through 2024-08-01.
4. Kässi, O. *Online Labour Index worker data codebook*. Project-supplied copy, last updated 2020-11-23. The codebook links to the worker-supplement methodology: [Measuring the supply of digital labour](https://ilabour.oii.ox.ac.uk/measuring-the-supply-of-digital-labour-how-the-oli-worker-supplement-is-constructed/).
5. Kässi, O., and Lehdonvirta, V. (2018). Online Labour Index: Measuring the online gig economy for policy and research. *Technological Forecasting and Social Change, 137*, 241–248.
6. Stephany, F., Kässi, O., Rani, U., and Lehdonvirta, V. (2021). Online Labour Index 2020: New ways to measure the world's remote freelancing market. *Big Data & Society, 8*. [arXiv:2105.09148](https://arxiv.org/abs/2105.09148).
7. Online Labour Observatory (ILO and Oxford Internet Institute). [Website](https://onlinelabourobservatory.org/).
8. United Nations. *Goal 8: Decent Work and Economic Growth*. [SDG 8](https://sdgs.un.org/goals/goal8).
9. CommiLink category and limit configuration: [`ds/src/config.py`](ds/src/config.py). The project-supplied geography file is listed in [`ds/data/raw_checksums.txt`](ds/data/raw_checksums.txt); its upstream publisher and release details have not been confirmed.

<br>

## About the base app

CommiLink is a Flutter and Supabase app for commissioning freelance work, with escrow payments, orders, chat and a wallet. It was built by a 3rd-year Application Development team in [ZhaiSpace/CommiLink](https://github.com/ZhaiSpace/CommiLink), and this repository is a fork of it. Their backend notes are in [`BACKEND_CHANGES.md`](BACKEND_CHANGES.md).
