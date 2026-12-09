"""Shared settings for the Data Science pipeline."""
from pathlib import Path

DS_ROOT = Path(__file__).resolve().parent.parent          # .../CommiLink/ds
RAW_FIVERR = DS_ROOT / "data" / "raw" / "fiverr"          # put the Hugging Face download here
RAW_OLI = DS_ROOT / "data" / "raw" / "oli"                # Online Labour Index files
RAW_UPWORK = DS_ROOT / "data" / "raw" / "upwork"          # optional dataset
PROCESSED = DS_ROOT / "data" / "processed"                # insights.json and cleaned tables
FIGURES = DS_ROOT / "reports" / "figures"

# BSP USD -> PHP reference rate, bulletin dated 2026-12-04.
USD_TO_PHP = 64.1090
USD_TO_PHP_SOURCE = "BSP, 2026-12-04: https://www.bsp.gov.ph/statistics/external/exchrates.aspx"

# CommiLink's limits, from the 3rd years' supabase/schema_v2.sql
PRICE_MIN_PHP = 50
PRICE_MAX_PHP = 50_000
DELIVERY_MIN_DAYS = 1
DELIVERY_MAX_DAYS = 60
COMMILINK_CATEGORIES = ["Design", "Programming", "Video", "Writing"]

# Trust score (Bayesian average): weight C = how many "average" reviews every
# listing starts with. Tune it in the notebook and justify the value.
TRUST_PRIOR_WEIGHT = 20
