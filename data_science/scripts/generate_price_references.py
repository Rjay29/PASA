
import pandas as pd
import json
from pathlib import Path

# ==========================================
# 1. CONFIGURATION
# ==========================================

from workspace_config import BASE_DIR
EDA_DIR = BASE_DIR / "EDA_Results"
OUTPUT_DIR = BASE_DIR / "Price_Insights"

OUTPUT_DIR.mkdir(exist_ok=True)

MINIMUM_VERIFIED_COUNT = 30
MAXIMUM_MEDIAN_DIFFERENCE = 10

# ==========================================
# 2. LOAD EDA RESULTS
# ==========================================

stats = pd.read_csv(
    EDA_DIR / "price_summary_by_product.csv"
)

comparison = pd.read_csv(
    EDA_DIR / "verified_subset_comparison.csv"
)

# ==========================================
# 3. MERGE STATISTICAL RESULTS
# ==========================================

references = stats.merge(
    comparison[
        [
            "product_type",
            "verified_count",
            "verified_median",
            "absolute_difference_percent"
        ]
    ],
    on="product_type",
    how="left",
    validate="one_to_one"
)

# ==========================================
# 4. CLASSIFY MEDIAN STABILITY
# ==========================================

def classify_stability(difference):

    if pd.isna(difference):
        return "Unknown"

    if difference <= 10:
        return "High"

    if difference <= 25:
        return "Moderate"

    return "Low"


references["median_stability"] = (
    references["absolute_difference_percent"]
    .apply(classify_stability)
)

# ==========================================
# 5. DETERMINE APP DISPLAY ELIGIBILITY
# ==========================================

references["app_display_eligible"] = (
    (
        references["verified_count"]
        >= MINIMUM_VERIFIED_COUNT
    )
    &
    (
        references["absolute_difference_percent"]
        <= MAXIMUM_MEDIAN_DIFFERENCE
    )
)

# ==========================================
# 6. FORMULATE PRICE REFERENCES
# ==========================================

references["lower_reference_usd"] = (
    references["q1"]
)

references["typical_reference_usd"] = (
    references["median"]
)

references["upper_reference_usd"] = (
    references["q3"]
)

references["currency"] = "USD"

references["data_source"] = (
    "Amazon Reviews 2023 - Office Products"
)

references["price_basis"] = (
    "Historical retail listing prices"
)

references["disclaimer"] = (
    "Historical Amazon listing prices in USD. "
    "Not current Philippine retail prices "
    "or recommended secondhand selling prices. "
    "Package quantities may vary."
)

# ==========================================
# 7. SELECT OUTPUT COLUMNS
# ==========================================

output_columns = [
    "product_type",
    "record_count",
    "verified_count",
    "lower_reference_usd",
    "typical_reference_usd",
    "upper_reference_usd",
    "mean",
    "standard_deviation",
    "iqr",
    "coefficient_of_variation",
    "verified_median",
    "absolute_difference_percent",
    "median_stability",
    "app_display_eligible",
    "currency",
    "data_source",
    "price_basis",
    "disclaimer"
]

references = references[output_columns].copy()

# ==========================================
# 8. VALIDATE PRICE REFERENCES
# ==========================================

assert references["product_type"].is_unique

assert (
    references["lower_reference_usd"]
    <= references["typical_reference_usd"]
).all()

assert (
    references["typical_reference_usd"]
    <= references["upper_reference_usd"]
).all()

assert (
    references["lower_reference_usd"] > 0
).all()

assert references["record_count"].sum() == 2719

# ==========================================
# 9. CREATE APP-ELIGIBLE SUBSET
# ==========================================

app_references = references[
    references["app_display_eligible"]
].copy()

# ==========================================
# 10. EXPORT CSV FILES
# ==========================================

references.to_csv(
    OUTPUT_DIR / "pasa_price_references.csv",
    index=False,
    encoding="utf-8-sig"
)

app_references.to_csv(
    OUTPUT_DIR / "pasa_app_price_references.csv",
    index=False,
    encoding="utf-8-sig"
)

# ==========================================
# 11. EXPORT JSON FOR APP INTEGRATION
# ==========================================

json_data = {
    "feature": "PASA Retail Price Insights",
    "dataset": "Amazon Reviews 2023",
    "source_category": "Office Products",
    "currency": "USD",
    "method": "Median and interquartile range",
    "total_analytical_records": int(
        references["record_count"].sum()
    ),
    "total_analyzed_product_types": len(references),
    "app_display_product_types": len(app_references),
    "display_criteria": {
        "minimum_verified_count": MINIMUM_VERIFIED_COUNT,
        "maximum_median_difference_percent":
            MAXIMUM_MEDIAN_DIFFERENCE
    },
    "products": json.loads(
        app_references.to_json(orient="records")
    )
}

with open(
    OUTPUT_DIR / "pasa_price_insights.json",
    "w",
    encoding="utf-8"
) as file:

    json.dump(
        json_data,
        file,
        indent=4,
        ensure_ascii=False,
        allow_nan=False
    )

# ==========================================
# 12. DISPLAY RESULTS
# ==========================================

print("\n===== PASA PRICE REFERENCES =====")

print(
    references[
        [
            "product_type",
            "record_count",
            "verified_count",
            "lower_reference_usd",
            "typical_reference_usd",
            "upper_reference_usd",
            "median_stability",
            "app_display_eligible"
        ]
    ].to_string(index=False)
)

print("\n===== APP-ELIGIBLE PRODUCT TYPES =====")

print(
    app_references[
        [
            "product_type",
            "typical_reference_usd",
            "verified_count",
            "median_stability"
        ]
    ].to_string(index=False)
)

print("\n===== SUMMARY =====")

print(f"Analyzed product types: {len(references)}")
print(f"App-eligible types: {len(app_references)}")
print(f"Output directory: {OUTPUT_DIR}")

print("\nPrice reference generation completed!")
