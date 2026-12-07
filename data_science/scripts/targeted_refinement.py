
import pandas as pd
from pathlib import Path

# ==========================================
# 1. FILE CONFIGURATION
# ==========================================

from workspace_config import BASE_DIR

INPUT_FILE = BASE_DIR / "pasa_refined_dataset.csv"
VERIFIED_FILE = BASE_DIR / "pasa_verified_validation_sample.csv"

OUTPUT_FILE = BASE_DIR / "pasa_final_candidate_dataset.csv"
REVIEW_FILE = BASE_DIR / "pasa_targeted_review.csv"
REPORT_FILE = BASE_DIR / "pasa_targeted_report.csv"
SAMPLE_FILE = BASE_DIR / "pasa_revalidation_sample.csv"
ERROR_FILE = BASE_DIR / "pasa_validation_errors.csv"

RANDOM_SEED = 44
SAMPLE_SIZE = 30
MIN_RECORDS = 30

SELECTED_TYPES = [
    "Notebook",
    "Graphing Calculator",
    "Scientific Calculator",
    "Mechanical Pencil",
    "Pencil Case",
    "Stapler"
]

REFINEMENT_TYPES = [
    "Scientific Calculator",
    "Mechanical Pencil",
    "Pencil Case",
    "Stapler"
]

VALIDATION_COLUMNS = [
    "is_relevant",
    "correct_product_type",
    "is_single_item",
    "price_plausible"
]

# ==========================================
# 2. LOAD DATASETS
# ==========================================

df = pd.read_csv(
    INPUT_FILE,
    dtype={"product_id": str}
)

verified = pd.read_csv(
    VERIFIED_FILE,
    dtype={"product_id": str}
)

for column in VALIDATION_COLUMNS:
    verified[column] = (
        verified[column]
        .astype("string")
        .str.strip()
        .str.lower()
    )

assert verified["product_id"].is_unique

assert verified[VALIDATION_COLUMNS].isin(
    ["yes", "no", "uncertain"]
).all().all(), "Invalid or missing validation labels"

verified["accepted"] = (
    verified[VALIDATION_COLUMNS]
    .eq("yes")
    .all(axis=1)
)

# ==========================================
# 3. ANALYZE VERIFIED ERRORS
# ==========================================

errors = verified[
    verified["product_type"].isin(SELECTED_TYPES)
    & ~verified["accepted"]
].copy()

errors.to_csv(
    ERROR_FILE,
    index=False,
    encoding="utf-8-sig"
)

print("===== VERIFIED VALIDATION ERRORS =====")

print(
    errors[
        ["product_type", "title", "review_notes"]
    ].to_string(index=False)
)

# ==========================================
# 4. SELECT PRODUCT TYPES
# ==========================================

df = df[
    df["product_type"].isin(SELECTED_TYPES)
].copy()

initial_count = len(df)

df["targeted_review_reason"] = ""

# ==========================================
# 5. FLAG KNOWN INVALID PRODUCTS
# ==========================================

rejected_ids = set(errors["product_id"])

mask = df["product_id"].isin(rejected_ids)

df.loc[
    mask,
    "targeted_review_reason"
] += "Failed previous validation; "

# ==========================================
# 6. ADDITIONAL MULTIPACK FILTERING
# ==========================================

MULTIPACK_PATTERN = (
    r"\b(?:"
    r"sold as \d+|"
    r"\d+\s*each|"
    r"\d+\s*/\s*(?:pk|pack|box)|"
    r"\d+\s*[- ]?\s*(?:pk|ct|pcs|pieces)|"
    r"pack\s*of\s*\d+|"
    r"set\s*of\s*\d+|"
    r"multipack|bundle|"
    r"\d+\s*per\s*(?:pack|box)"
    r")\b"
)

mask = (
    df["product_type"].isin(REFINEMENT_TYPES)
    & df["title"].str.contains(
        MULTIPACK_PATTERN,
        case=False,
        regex=True,
        na=False
    )
)

df.loc[
    mask,
    "targeted_review_reason"
] += "Potential multipack; "

# ==========================================
# 7. PRODUCT-SPECIFIC FILTERING
# ==========================================

PRODUCT_RULES = {

    "Scientific Calculator": (
        r"\b(?:"
        r"calculator case|calculator cover|"
        r"calculator pouch|screen protector|"
        r"replacement|calculator manual|"
        r"calculator guide|calculator sticker"
        r")\b"
    ),

    "Mechanical Pencil": (
        r"\b(?:"
        r"lead refill|pencil refill|"
        r"replacement lead|lead refills|"
        r"replacement eraser|"
        r"pencil sharpener|pencil grip"
        r")\b"
    ),

    "Pencil Case": (
        r"\b(?:"
        r"cosmetic bag|makeup bag|"
        r"makeup pouch|toiletry bag|"
        r"eyeglass case|phone case|"
        r"pencil case pattern"
        r")\b"
    ),

    "Stapler": (
        r"\b(?:"
        r"staple remover|staple refill|"
        r"replacement staples|"
        r"stapler repair|stapler parts|"
        r"surgical stapler|upholstery stapler|"
        r"pneumatic stapler|staple gun"
        r")\b"
    )
}

for product_type, pattern in PRODUCT_RULES.items():

    mask = (
        df["product_type"].eq(product_type)
        & df["title"].str.contains(
            pattern,
            case=False,
            regex=True,
            na=False
        )
    )

    df.loc[
        mask,
        "targeted_review_reason"
    ] += "Potential accessory or incorrect type; "

# ==========================================
# 8. SEPARATE CANDIDATES AND REVIEW ITEMS
# ==========================================

review_mask = df["targeted_review_reason"].ne("")

review = df.loc[review_mask].copy()
final = df.loc[~review_mask].copy()

assert initial_count == len(final) + len(review)

assert final["product_id"].is_unique
assert final["price_usd"].notna().all()
assert (final["price_usd"] > 0).all()

# ==========================================
# 9. GENERATE FRESH VALIDATION SAMPLES
# ==========================================

# Do not reuse previously reviewed products.

previous_ids = set(verified["product_id"])

unseen = final[
    ~final["product_id"].isin(previous_ids)
].copy()

samples = []

for product_type, group in unseen.groupby(
    "product_type"
):

    sample = group.sample(
        n=min(SAMPLE_SIZE, len(group)),
        random_state=RANDOM_SEED
    )

    samples.append(sample)

validation = pd.concat(
    samples,
    ignore_index=True
)

validation = validation[[
    "product_id",
    "title",
    "product_type",
    "original_categories",
    "price_usd"
]].copy()

for column in VALIDATION_COLUMNS:
    validation[column] = ""

validation["review_notes"] = ""

assert not validation["product_id"].isin(
    previous_ids
).any()

# ==========================================
# 10. GENERATE REFINEMENT REPORT
# ==========================================

report = pd.DataFrame({
    "product_type": SELECTED_TYPES
})

report["input_records"] = (
    report["product_type"]
    .map(df["product_type"].value_counts())
    .fillna(0)
    .astype(int)
)

report["flagged_records"] = (
    report["product_type"]
    .map(review["product_type"].value_counts())
    .fillna(0)
    .astype(int)
)

report["retained_records"] = (
    report["product_type"]
    .map(final["product_type"].value_counts())
    .fillna(0)
    .astype(int)
)

report["fresh_validation_samples"] = (
    report["product_type"]
    .map(validation["product_type"].value_counts())
    .fillna(0)
    .astype(int)
)

report["meets_minimum_count"] = (
    report["retained_records"] >= MIN_RECORDS
)

# ==========================================
# 11. EXPORT RESULTS
# ==========================================

final.to_csv(
    OUTPUT_FILE,
    index=False,
    encoding="utf-8-sig"
)

review.to_csv(
    REVIEW_FILE,
    index=False,
    encoding="utf-8-sig"
)

report.to_csv(
    REPORT_FILE,
    index=False,
    encoding="utf-8-sig"
)

validation.to_csv(
    SAMPLE_FILE,
    index=False,
    encoding="utf-8-sig"
)

# ==========================================
# 12. DISPLAY RESULTS
# ==========================================

print("\n===== TARGETED REFINEMENT REPORT =====")
print(report.to_string(index=False))

print("\n===== RECORD ACCOUNTING =====")
print(f"Selected input records: {initial_count:,}")
print(f"Flagged records: {len(review):,}")
print(f"Retained records: {len(final):,}")
print(f"Fresh validation samples: {len(validation):,}")

print("\n===== GENERATED FILES =====")
print(OUTPUT_FILE.name)
print(REVIEW_FILE.name)
print(REPORT_FILE.name)
print(SAMPLE_FILE.name)
print(ERROR_FILE.name)

print("\nTargeted refinement completed!")
