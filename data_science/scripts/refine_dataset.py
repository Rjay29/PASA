
import pandas as pd
from pathlib import Path

from workspace_config import BASE_DIR

INPUT_FILE = BASE_DIR / "pasa_cleaned_dataset.csv"
OUTPUT_FILE = BASE_DIR / "pasa_refined_dataset.csv"
REVIEW_FILE = BASE_DIR / "pasa_refinement_review.csv"
REPORT_FILE = BASE_DIR / "pasa_refinement_report.csv"
SUMMARY_FILE = BASE_DIR / "pasa_refined_summary.csv"
SAMPLE_FILE = BASE_DIR / "pasa_final_validation_sample.csv"

MIN_RECORDS = 30
RANDOM_SEED = 43

# 1. Load candidate dataset

df = pd.read_csv(INPUT_FILE)
original_count = len(df)

# 2. Define additional review rules

RULES = {
    "Potential irrelevant product": (
        r"\b(?:makeup|cosmetic|blusher|face powder|"
        r"body glitter|party decorations?|"
        r"paper trimmer|guillotine|"
        r"medical records organizer|"
        r"fridge calendar|desk organizer)\b"
    ),

    "Potential multipack or bundle": (
        r"\b(?:bundle|multipack|value set|"
        r"geometry set|stationery kit|"
        r"wallet of \d+|"
        r"\d+\s*/\s*(?:pack|carton|box)|"
        r"\d+\s*[- ]?\s*(?:piece|pc|pcs)\s*(?:set|kit)|"
        r"\d+\s*(?:rolls|packs|cartons)|"
        r"set of|pack of|"
        r"\d+\s*[- ]?\s*pack)\b"
    ),

    "Potential non-new condition": (
        r"\b(?:renewed|refurbished|pre-owned|"
        r"secondhand|second-hand|"
        r"not operable|for parts)\b"
    ),

    "Potential industrial paper": (
        r"\b(?:wide format|plotter paper|"
        r"engineering rolls?|cad bond paper)\b"
    )
}

# 3. Apply additional review flags

df["refinement_reason"] = ""

for reason, pattern in RULES.items():

    mask = df["title"].str.contains(
        pattern,
        case=False,
        regex=True,
        na=False
    )

    df.loc[mask, "refinement_reason"] += reason + "; "

# 4. Flag suspicious calculator prices

calculator_mask = (
    df["product_type"].isin([
        "Basic Calculator",
        "Scientific Calculator",
        "Graphing Calculator"
    ])
    & (df["price_usd"] < 1)
)

df.loc[
    calculator_mask,
    "refinement_reason"
] += "Suspiciously low calculator price; "

# 5. Separate refined candidates and review items

review_mask = df["refinement_reason"].ne("")

review_df = df.loc[review_mask].copy()
refined_df = df.loc[~review_mask].copy()

# 6. Generate product-level summary

summary = refined_df.groupby("product_type").agg(
    record_count=("price_usd", "count"),
    minimum_price=("price_usd", "min"),
    maximum_price=("price_usd", "max"),
    mean_price=("price_usd", "mean"),
    median_price=("price_usd", "median"),
    standard_deviation=("price_usd", "std"),
    q1=("price_usd", lambda x: x.quantile(0.25)),
    q3=("price_usd", lambda x: x.quantile(0.75))
).reset_index()

summary["iqr"] = summary["q3"] - summary["q1"]

summary["meets_minimum_count"] = (
    summary["record_count"] >= MIN_RECORDS
)

summary = summary.sort_values(
    "record_count",
    ascending=False
)

# 7. Generate fresh validation samples

samples = []

for product_type, group in refined_df.groupby("product_type"):

    sample = group.sample(
        n=min(20, len(group)),
        random_state=RANDOM_SEED
    )

    samples.append(sample)

validation = pd.concat(samples, ignore_index=True)

validation = validation[[
    "product_id",
    "title",
    "product_type",
    "original_categories",
    "price_usd"
]].copy()

validation["is_relevant"] = ""
validation["correct_product_type"] = ""
validation["is_single_item"] = ""
validation["price_plausible"] = ""
validation["review_notes"] = ""

# 8. Generate refinement report

report = pd.DataFrame({
    "metric": [
        "Input candidate records",
        "Additional review records",
        "Refined candidate records",
        "Product types",
        "Product types meeting minimum count"
    ],
    "value": [
        original_count,
        len(review_df),
        len(refined_df),
        refined_df["product_type"].nunique(),
        summary["meets_minimum_count"].sum()
    ]
})

# 9. Verify record accounting

assert original_count == len(review_df) + len(refined_df)

assert refined_df["product_id"].is_unique

assert refined_df["price_usd"].notna().all()

assert (refined_df["price_usd"] > 0).all()

# 10. Export files

refined_df.to_csv(
    OUTPUT_FILE, index=False, encoding="utf-8-sig"
)

review_df.to_csv(
    REVIEW_FILE, index=False, encoding="utf-8-sig"
)

report.to_csv(
    REPORT_FILE, index=False, encoding="utf-8-sig"
)

summary.to_csv(
    SUMMARY_FILE, index=False, encoding="utf-8-sig"
)

validation.to_csv(
    SAMPLE_FILE, index=False, encoding="utf-8-sig"
)

# 11. Display results

print("===== REFINEMENT REPORT =====")
print(report.to_string(index=False))

print("\n===== PRODUCT SUMMARY =====")
print(summary.round(2).to_string(index=False))

print("\n===== GENERATED FILES =====")
print(OUTPUT_FILE.name)
print(REVIEW_FILE.name)
print(REPORT_FILE.name)
print(SUMMARY_FILE.name)
print(SAMPLE_FILE.name)

print("\nDataset refinement completed!")
