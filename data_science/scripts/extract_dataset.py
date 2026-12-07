
import gzip
import json
import re
import pandas as pd
from pathlib import Path

from workspace_config import BASE_DIR

INPUT_FILE = BASE_DIR / "meta_Office_Products.jsonl.gz"
OUTPUT_FILE = BASE_DIR / "pasa_school_items.csv"

# Candidate categories relevant to PASA
KEYWORDS = {
    "Calculators": [
        "calculator",
        "scientific calculator",
        "graphing calculator"
    ],
    "Drafting Tools": [
        "drafting",
        "drawing compass",
        "protractor",
        "architectural scale",
        "t-square",
        "set square"
    ],
    "Notebooks and Paper": [
        "notebook",
        "notepad",
        "graph paper",
        "bond paper",
        "composition book"
    ],
    "Writing Materials": [
        "ballpoint pen",
        "gel pen",
        "mechanical pencil",
        "highlighter",
        "pencil set",
        "eraser"
    ],
    "Bags and Cases": [
        "school backpack",
        "school bag",
        "pencil case",
        "pencil pouch"
    ],
    "School Supplies": [
        "school supplies",
        "school scissors",
        "glue stick",
        "stapler",
        "binder",
        "ruler"
    ]
}

patterns = {
    category: re.compile(
        r"\b(?:" + "|".join(map(re.escape, words)) + r")\b",
        re.IGNORECASE
    )
    for category, words in KEYWORDS.items()
}

records = []
total_records = 0

print("Processing dataset...")

with gzip.open(INPUT_FILE, "rt", encoding="utf-8") as file:
    for line in file:
        item = json.loads(line)
        total_records += 1

        title = item.get("title") or ""

        for category, pattern in patterns.items():
            if pattern.search(title):
                records.append({
                    "product_id": item.get("parent_asin"),
                    "title": title,
                    "pasa_category": category,
                    "original_categories": json.dumps(
                        item.get("categories", []),
                        ensure_ascii=False
                    ),
                    "price_usd": item.get("price"),
                    "average_rating": item.get("average_rating"),
                    "rating_number": item.get("rating_number"),
                    "store": item.get("store")
                })
                break

        if total_records % 100000 == 0:
            print(f"Processed {total_records:,} records...")

df = pd.DataFrame(records, columns=[
    "product_id", "title", "pasa_category",
    "original_categories", "price_usd",
    "average_rating", "rating_number", "store"
])

df["price_usd"] = pd.to_numeric(
    df["price_usd"], errors="coerce"
)

df.to_csv(OUTPUT_FILE, index=False, encoding="utf-8-sig")

print("\n===== DATASET SUMMARY =====")
print(f"Total original records: {total_records:,}")
print(f"Matched school items: {len(df):,}")
print(f"Records with valid positive prices: "
      f"{(df['price_usd'] > 0).sum():,}")

print("\n===== CATEGORY DISTRIBUTION =====")
print(df["pasa_category"].value_counts())

print("\n===== MISSING VALUES =====")
print(df.isnull().sum())

print("\n===== FILE SAVED =====")
print(OUTPUT_FILE)
print(f"File size: {OUTPUT_FILE.stat().st_size / 1024**2:.2f} MB")