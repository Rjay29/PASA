
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path

# ==========================================
# 1. CONFIGURATION
# ==========================================

from workspace_config import BASE_DIR
OUTPUT_DIR = BASE_DIR / "EDA_Results"

OUTPUT_DIR.mkdir(exist_ok=True)

DATASET_PATH = (
    BASE_DIR / "pasa_final_analytical_dataset.csv"
)

sns.set_theme(style="whitegrid")

# ==========================================
# 2. LOAD DATASET
# ==========================================

df = pd.read_csv(
    DATASET_PATH,
    dtype={"product_id": str}
)

print("\n===== DATASET OVERVIEW =====")
print(f"Total records: {len(df):,}")
print(f"Total columns: {len(df.columns)}")
print(f"Product types: {df['product_type'].nunique()}")

print("\n===== DATA TYPES =====")
print(df.dtypes)

print("\n===== MISSING VALUES =====")
print(df.isnull().sum())

print("\n===== DUPLICATE PRODUCT IDs =====")
print(df["product_id"].duplicated().sum())

# ==========================================
# 3. DATASET QUALITY SUMMARY
# ==========================================

quality_summary = pd.DataFrame({
    "column": df.columns,
    "data_type": df.dtypes.astype(str).values,
    "missing_values": df.isnull().sum().values,
    "missing_percentage": (
        df.isnull().mean().values * 100
    ).round(2),
    "unique_values": df.nunique().values
})

quality_summary.to_csv(
    OUTPUT_DIR / "dataset_quality_summary.csv",
    index=False
)

# ==========================================
# 4. PRODUCT TYPE DISTRIBUTION
# ==========================================

product_distribution = (
    df["product_type"]
    .value_counts()
    .rename_axis("product_type")
    .reset_index(name="record_count")
)

product_distribution["percentage"] = (
    product_distribution["record_count"]
    / len(df) * 100
).round(2)

product_distribution.to_csv(
    OUTPUT_DIR / "product_distribution.csv",
    index=False
)

print("\n===== PRODUCT DISTRIBUTION =====")
print(product_distribution.to_string(index=False))

plt.figure(figsize=(10, 7))

sns.barplot(
    data=product_distribution,
    x="record_count",
    y="product_type"
)

plt.title("Distribution of School Item Records")
plt.xlabel("Number of Records")
plt.ylabel("Product Type")
plt.tight_layout()

plt.savefig(
    OUTPUT_DIR / "01_product_distribution.png",
    dpi=300
)

plt.close()

# ==========================================
# 5. OVERALL PRICE DISTRIBUTION
# ==========================================

print("\n===== OVERALL PRICE STATISTICS =====")
print(df["price_usd"].describe())

plt.figure(figsize=(10, 6))

sns.histplot(
    data=df,
    x="price_usd",
    bins=50,
    kde=True
)

plt.title("Overall Retail Listing Price Distribution")
plt.xlabel("Price (USD)")
plt.ylabel("Frequency")
plt.tight_layout()

plt.savefig(
    OUTPUT_DIR / "02_overall_price_distribution.png",
    dpi=300
)

plt.close()

# ==========================================
# 6. PRICE STATISTICS PER PRODUCT TYPE
# ==========================================

price_summary = (
    df.groupby("product_type")["price_usd"]
    .agg(
        record_count="count",
        minimum="min",
        maximum="max",
        mean="mean",
        median="median",
        standard_deviation="std",
        q1=lambda x: x.quantile(0.25),
        q3=lambda x: x.quantile(0.75)
    )
    .reset_index()
)

price_summary["iqr"] = (
    price_summary["q3"]
    - price_summary["q1"]
)

price_summary["coefficient_of_variation"] = (
    price_summary["standard_deviation"]
    / price_summary["mean"] * 100
)

price_summary = price_summary.sort_values(
    "median",
    ascending=False
)

price_summary.round(2).to_csv(
    OUTPUT_DIR / "price_summary_by_product.csv",
    index=False
)

print("\n===== PRICE SUMMARY BY PRODUCT =====")
print(price_summary.round(2).to_string(index=False))

# ==========================================
# 7. MEDIAN PRICE COMPARISON
# ==========================================

plt.figure(figsize=(10, 7))

sns.barplot(
    data=price_summary,
    x="median",
    y="product_type"
)

plt.title("Median Retail Listing Price by Product Type")
plt.xlabel("Median Price (USD)")
plt.ylabel("Product Type")
plt.tight_layout()

plt.savefig(
    OUTPUT_DIR / "03_median_price_comparison.png",
    dpi=300
)

plt.close()

# ==========================================
# 8. PRICE BOXPLOTS
# ==========================================

product_order = (
    price_summary["product_type"].tolist()
)

plt.figure(figsize=(12, 8))

sns.boxplot(
    data=df,
    x="price_usd",
    y="product_type",
    order=product_order
)

plt.title("Price Distribution by Product Type")
plt.xlabel("Retail Listing Price (USD)")
plt.ylabel("Product Type")
plt.tight_layout()

plt.savefig(
    OUTPUT_DIR / "04_price_boxplots.png",
    dpi=300
)

plt.close()

# ==========================================
# 9. INDIVIDUAL PRODUCT DISTRIBUTIONS
# ==========================================

for product_type in product_order:

    subset = df[
        df["product_type"] == product_type
    ]

    filename = (
        product_type.lower().replace(" ", "_")
    )

    plt.figure(figsize=(9, 5))

    sns.histplot(
        data=subset,
        x="price_usd",
        bins=25,
        kde=True
    )

    plt.axvline(
        subset["price_usd"].median(),
        linestyle="--",
        label="Median"
    )

    plt.title(f"{product_type} Price Distribution")
    plt.xlabel("Retail Listing Price (USD)")
    plt.ylabel("Frequency")
    plt.legend()
    plt.tight_layout()

    plt.savefig(
        OUTPUT_DIR / f"distribution_{filename}.png",
        dpi=300
    )

    plt.close()

# ==========================================
# 10. HUMAN-VERIFIED SUBSET COMPARISON
# ==========================================

verified = df[
    df["verification_status"] == "Human verified"
].copy()

full_stats = (
    df.groupby("product_type")["price_usd"]
    .agg(
        full_count="count",
        full_median="median",
        full_mean="mean"
    )
)

verified_stats = (
    verified.groupby("product_type")["price_usd"]
    .agg(
        verified_count="count",
        verified_median="median",
        verified_mean="mean"
    )
)

comparison = full_stats.join(
    verified_stats,
    how="left"
).reset_index()

comparison["median_difference_usd"] = (
    comparison["verified_median"]
    - comparison["full_median"]
)

comparison["absolute_difference_percent"] = (
    comparison["median_difference_usd"].abs()
    / comparison["full_median"] * 100
)

comparison.round(2).to_csv(
    OUTPUT_DIR / "verified_subset_comparison.csv",
    index=False
)

print("\n===== VERIFIED SUBSET COMPARISON =====")
print(comparison.round(2).to_string(index=False))

comparison_plot = comparison.melt(
    id_vars="product_type",
    value_vars=[
        "full_median",
        "verified_median"
    ],
    var_name="dataset",
    value_name="median_price"
)

comparison_plot["dataset"] = (
    comparison_plot["dataset"].replace({
        "full_median": "Full Dataset",
        "verified_median": "Human-Verified Subset"
    })
)

plt.figure(figsize=(12, 8))

sns.barplot(
    data=comparison_plot,
    x="median_price",
    y="product_type",
    hue="dataset"
)

plt.title("Full Dataset vs Human-Verified Subset")
plt.xlabel("Median Price (USD)")
plt.ylabel("Product Type")
plt.legend(title="Dataset")
plt.tight_layout()

plt.savefig(
    OUTPUT_DIR / "05_verified_subset_comparison.png",
    dpi=300
)

plt.close()

# ==========================================
# 11. FINAL SUMMARY
# ==========================================

print("\n===== EDA COMPLETED =====")
print(f"Total records: {len(df):,}")
print(f"Human-verified records: {len(verified):,}")
print(f"Product types: {df['product_type'].nunique()}")
print(f"Output folder: {OUTPUT_DIR}")

print("\n===== GENERATED FILES =====")

for file in sorted(OUTPUT_DIR.iterdir()):
    print(file.name)
