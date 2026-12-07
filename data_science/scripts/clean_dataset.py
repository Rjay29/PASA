
import pandas as pd
from pathlib import Path

# ==========================================
# 1. FILE CONFIGURATION
# ==========================================

from workspace_config import BASE_DIR

INPUT_FILE = BASE_DIR / "pasa_school_items.csv"
OUTPUT_FILE = BASE_DIR / "pasa_cleaned_dataset.csv"
REVIEW_FILE = BASE_DIR / "pasa_review_items.csv"
REPORT_FILE = BASE_DIR / "data_cleaning_report.csv"
EXCLUDED_FILE = BASE_DIR / "pasa_excluded_items.csv"

# ==========================================
# 2. LOAD DATASET
# ==========================================

df = pd.read_csv(INPUT_FILE, dtype={"product_id": str})

original_count = len(df)
report = []
excluded = []

print("Original records:", original_count)

# ==========================================
# 3. BASIC DATA CLEANING
# ==========================================

def remove_records(data, mask, reason):
    removed = data.loc[mask].copy()
    removed["exclusion_reason"] = reason
    excluded.append(removed)

    report.append({
        "cleaning_step": reason,
        "records_removed": len(removed)
    })

    return data.loc[~mask].copy()


df["title"] = df["title"].astype("string").str.strip()
df["product_id"] = df["product_id"].str.strip()

df = remove_records(
    df,
    df["title"].isna() | df["title"].eq("").fillna(False),
    "Missing product title"
)

df = remove_records(
    df,
    df["product_id"].isna() | df["product_id"].eq(""),
    "Missing product ID"
)

df["price_usd"] = pd.to_numeric(
    df["price_usd"],
    errors="coerce"
)

df = remove_records(
    df,
    df["price_usd"].isna(),
    "Missing or invalid price"
)

df = remove_records(
    df,
    df["price_usd"] <= 0,
    "Zero or negative price"
)

df = remove_records(
    df,
    df.duplicated(subset=["product_id"], keep="first"),
    "Duplicate product ID"
)

# ==========================================
# 4. REMOVE CLEARLY IRRELEVANT PRODUCTS
# ==========================================

IRRELEVANT_PATTERN = (
    r"\b(?:"
    r"drafting chair|office chair|gaming chair|"
    r"bar stool|laptop desk|notebook cart|"
    r"computer desk|laptop stand|"
    r"notebook computer|laptop computer|"
    r"printer toner|toner cartridge|"
    r"ink cartridge|receipt printer|"
    r"cash register|calculator ribbon"
    r")\b"
)

irrelevant_mask = df["title"].str.contains(
    IRRELEVANT_PATTERN,
    case=False,
    regex=True,
    na=False
)

df = remove_records(
    df,
    irrelevant_mask,
    "Irrelevant product"
)

# ==========================================
# 5. FLAG PRODUCT ACCESSORIES
# ==========================================

ACCESSORY_PATTERN = (
    r"\b(?:"
    r"replacement|refills?|"
    r"protective case|calculator case|"
    r"calculator cover|spare parts?|"
    r"replacement blades?|"
    r"replacement battery"
    r")\b"
)

df["is_accessory"] = df["title"].str.contains(
    ACCESSORY_PATTERN,
    case=False,
    regex=True,
    na=False
)

# ==========================================
# 6. FLAG POTENTIAL BULK PRODUCTS
# ==========================================

BULK_PATTERN = (
    r"\b(?:"
    r"bulk|wholesale|"
    r"pack of \d+|"
    r"set of \d+|"
    r"\d+[\s-]*pack|"
    r"\d+[\s-]*count|"
    r"\d+[\s-]*pcs|"
    r"\d+[\s-]*pieces"
    r")\b"
)

df["is_bulk_candidate"] = df["title"].str.contains(
    BULK_PATTERN,
    case=False,
    regex=True,
    na=False
)

# ==========================================
# 7. REFINE PRODUCT TYPES
# ==========================================

PRODUCT_TYPES = {
    "Scientific Calculator": r"\bscientific calculator\b",
    "Graphing Calculator": r"\bgraphing calculator\b",
    "Basic Calculator": r"\bcalculator\b",
    "Protractor": r"\bprotractor\b",
    "Drawing Compass": r"\bdrawing compass\b",
    "Architectural Scale": r"\barchitectural scale\b",
    "T-Square": r"\bt[\s-]square\b",
    "Set Square": r"\bset square\b",
    "Graph Paper": r"\bgraph paper\b",
    "Bond Paper": r"\bbond paper\b",
    "Notebook": r"\bnotebooks?\b",
    "Notepad": r"\bnotepads?\b",
    "Ballpoint Pen": r"\bballpoint pens?\b",
    "Gel Pen": r"\bgel pens?\b",
    "Mechanical Pencil": r"\bmechanical pencils?\b",
    "Highlighter": r"\bhighlighters?\b",
    "Eraser": r"\berasers?\b",
    "Pencil Case": r"\bpencil (?:case|pouch)\b",
    "School Bag": r"\bschool (?:bag|backpack)\b",
    "Scissors": r"\bscissors\b",
    "Glue Stick": r"\bglue sticks?\b",
    "Stapler": r"\bstaplers?\b",
    "Binder": r"\bbinders?\b",
    "Ruler": r"\brulers?\b"
}

df["product_type"] = "Unclassified"

for product_type, pattern in PRODUCT_TYPES.items():
    mask = (
        df["product_type"].eq("Unclassified")
        & df["title"].str.contains(
            pattern,
            case=False,
            regex=True,
            na=False
        )
    )

    df.loc[mask, "product_type"] = product_type

# ==========================================
# 8. IDENTIFY POTENTIAL PRICE OUTLIERS
# ==========================================

df["is_price_outlier"] = False

eligible = df[
    ~df["is_accessory"]
    & ~df["is_bulk_candidate"]
    & df["product_type"].ne("Unclassified")
]

for product_type, group in eligible.groupby("product_type"):

    # Avoid estimating bounds from very small groups
    if len(group) < 30:
        continue

    q1 = group["price_usd"].quantile(0.25)
    q3 = group["price_usd"].quantile(0.75)

    iqr = q3 - q1

    if iqr == 0:
        continue

    lower_bound = q1 - 1.5 * iqr
    upper_bound = q3 + 1.5 * iqr

    outliers = group[
        (group["price_usd"] < lower_bound)
        | (group["price_usd"] > upper_bound)
    ]

    df.loc[outliers.index, "is_price_outlier"] = True

# ==========================================
# 9. SEPARATE REVIEW ITEMS
# ==========================================

review_mask = (
    df["is_accessory"]
    | df["is_bulk_candidate"]
    | df["is_price_outlier"]
    | df["product_type"].eq("Unclassified")
)

review_df = df.loc[review_mask].copy()
cleaned_df = df.loc[~review_mask].copy()

# ==========================================
# 10. SAVE OUTPUT FILES
# ==========================================

cleaned_df.to_csv(
    OUTPUT_FILE,
    index=False,
    encoding="utf-8-sig"
)

review_df.to_csv(
    REVIEW_FILE,
    index=False,
    encoding="utf-8-sig"
)

excluded_df = pd.concat(excluded, ignore_index=True)

excluded_df.to_csv(
    EXCLUDED_FILE,
    index=False,
    encoding="utf-8-sig"
)

report_df = pd.DataFrame(report)
report_df.to_csv(REPORT_FILE, index=False)

# ==========================================
# 11. DISPLAY CLEANING RESULTS
# ==========================================

print("\n===== DATA CLEANING REPORT =====")
print(report_df.to_string(index=False))

print("\n===== RECORD ACCOUNTING =====")
print(f"Original records: {original_count:,}")
print(f"Excluded records: {len(excluded_df):,}")
print(f"Records for review: {len(review_df):,}")
print(f"Cleaned candidate records: {len(cleaned_df):,}")

assert original_count == (
    len(excluded_df) + len(review_df) + len(cleaned_df)
), "Record accounting mismatch"

print("\n===== REVIEW FLAGS =====")
print(df[
    ["is_accessory", "is_bulk_candidate", "is_price_outlier"]
].sum())

print("\n===== CATEGORY DISTRIBUTION =====")
print(cleaned_df["pasa_category"].value_counts())

print("\n===== PRODUCT TYPE DISTRIBUTION =====")
print(cleaned_df["product_type"].value_counts())

print("\n===== PRICE SUMMARY (USD) =====")
print(cleaned_df["price_usd"].describe())

print("\n===== OUTPUT FILES =====")
print(OUTPUT_FILE.name)
print(REVIEW_FILE.name)
print(EXCLUDED_FILE.name)
print(REPORT_FILE.name)

print("\nData cleaning completed successfully!")
