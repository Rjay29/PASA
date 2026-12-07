
import pandas as pd
from pathlib import Path

from workspace_config import BASE_DIR

INPUT_FILE = BASE_DIR / "pasa_cleaned_dataset.csv"
SAMPLE_FILE = BASE_DIR / "pasa_validation_sample.csv"
SUMMARY_FILE = BASE_DIR / "pasa_product_summary.csv"
PRICE_REVIEW_FILE = BASE_DIR / "pasa_price_review.csv"

RANDOM_SEED = 42
SAMPLE_SIZE = 20
MIN_RECORDS = 30

# 1. Load cleaned candidate dataset
df = pd.read_csv(INPUT_FILE)

# 2. Check dataset integrity
print("===== DATASET INTEGRITY =====")
print(f"Total records: {len(df):,}")
print(f"Duplicate IDs: {df['product_id'].duplicated().sum()}")
print(f"Missing prices: {df['price_usd'].isna().sum()}")
print(f"Non-positive prices: {(df['price_usd'] <= 0).sum()}")

# 3. Generate product-level summary
summary = df.groupby("product_type").agg(
    record_count=("price_usd", "count"),
    minimum_price=("price_usd", "min"),
    maximum_price=("price_usd", "max"),
    median_price=("price_usd", "median"),
    mean_price=("price_usd", "mean"),
    standard_deviation=("price_usd", "std"),
    q1=("price_usd", lambda x: x.quantile(0.25)),
    q3=("price_usd", lambda x: x.quantile(0.75))
).reset_index()

summary["iqr"] = summary["q3"] - summary["q1"]

summary["sufficient_records"] = (
    summary["record_count"] >= MIN_RECORDS
)

summary = summary.sort_values(
    "record_count",
    ascending=False
)

summary.to_csv(
    SUMMARY_FILE,
    index=False,
    encoding="utf-8-sig"
)

# 4. Generate stratified validation sample
samples = []

for product_type, group in df.groupby("product_type"):

    sample = group.sample(
        n=min(SAMPLE_SIZE, len(group)),
        random_state=RANDOM_SEED
    )

    samples.append(sample)

validation = pd.concat(samples, ignore_index=True)

validation = validation[[
    "product_id",
    "title",
    "pasa_category",
    "product_type",
    "original_categories",
    "price_usd"
]].copy()

# Fields for manual validation
validation["is_relevant"] = ""
validation["correct_product_type"] = ""
validation["is_single_item"] = ""
validation["price_plausible"] = ""
validation["review_notes"] = ""

validation.to_csv(
    SAMPLE_FILE,
    index=False,
    encoding="utf-8-sig"
)

# 5. Identify suspiciously low prices
price_review = df[df["price_usd"] < 1].copy()

price_review.to_csv(
    PRICE_REVIEW_FILE,
    index=False,
    encoding="utf-8-sig"
)

# 6. Display results
print("\n===== PRODUCT SUMMARY =====")
print(summary.round(2).to_string(index=False))

print("\n===== VALIDATION SUMMARY =====")
print(f"Product types: {df['product_type'].nunique()}")
print(f"Validation samples: {len(validation):,}")
print(f"Products priced below $1: {len(price_review):,}")

print("\nProduct types with at least 30 records:")
print(summary["sufficient_records"].sum())

print("\n===== GENERATED FILES =====")
print(SAMPLE_FILE.name)
print(SUMMARY_FILE.name)
print(PRICE_REVIEW_FILE.name)

print("\nValidation preparation completed!")
