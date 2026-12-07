
import pandas as pd
from pathlib import Path

from workspace_config import BASE_DIR

# 1. Load candidate dataset and verified audit

df = pd.read_csv(
    BASE_DIR / "pasa_3000_candidate_dataset.csv",
    dtype={"product_id": str}
)

audit = pd.read_csv(
    BASE_DIR / "pasa_verified_final_quality_audit.csv",
    dtype={"product_id": str}
)

validation_columns = [
    "is_relevant",
    "correct_product_type",
    "is_single_item",
    "price_plausible"
]

# 2. Normalize validation labels

for column in validation_columns:
    audit[column] = (
        audit[column]
        .astype("string")
        .str.strip()
        .str.lower()
    )

assert audit[validation_columns].isin(
    ["yes", "no"]
).all().all()

assert audit["product_id"].is_unique

assert audit["product_id"].isin(
    df["product_id"]
).all()

# 3. Calculate audit acceptance

audit["accepted"] = (
    audit[validation_columns]
    .eq("yes")
    .all(axis=1)
)

accepted_ids = set(
    audit.loc[audit["accepted"], "product_id"]
)

rejected_ids = set(
    audit.loc[~audit["accepted"], "product_id"]
)

# 4. Generate quality audit report

audit_report = (
    audit.groupby("product_type")["accepted"]
    .agg(
        audited_records="count",
        accepted_records="sum"
    )
    .reset_index()
)

audit_report["rejected_records"] = (
    audit_report["audited_records"]
    - audit_report["accepted_records"]
)

audit_report["acceptance_rate_percent"] = (
    audit_report["accepted_records"]
    / audit_report["audited_records"]
    * 100
).round(2)

# 5. Identify exclusions

excluded_types = [
    "Eraser",
    "Highlighter"
]

df["exclusion_reason"] = ""

df.loc[
    df["product_id"].isin(rejected_ids),
    "exclusion_reason"
] = "Failed final quality audit"

df.loc[
    df["product_type"].isin(excluded_types)
    & df["exclusion_reason"].eq(""),
    "exclusion_reason"
] = "Product type excluded due to low audit acceptance"

excluded = df[
    df["exclusion_reason"].ne("")
].copy()

final = df[
    df["exclusion_reason"].eq("")
].copy()

# 6. Update verification status

newly_verified = final["product_id"].isin(
    accepted_ids
)

final.loc[
    newly_verified,
    "verification_status"
] = "Human verified"

final.loc[
    newly_verified,
    "screening_status"
] = "Human validation passed"

final = final.drop(columns=["exclusion_reason"])

# 7. Generate final dataset report

report = pd.DataFrame({
    "original_records":
        df["product_type"].value_counts(),

    "retained_records":
        final["product_type"].value_counts(),

    "excluded_records":
        excluded["product_type"].value_counts()
}).fillna(0).astype(int)

report = report.reset_index()
report = report.rename(
    columns={"index": "product_type"}
)

report = report.merge(
    audit_report,
    on="product_type",
    how="left"
)

# 8. Integrity checks

assert final["product_id"].is_unique
assert final["price_usd"].notna().all()
assert (final["price_usd"] > 0).all()

assert len(df) == len(final) + len(excluded)

assert not final["product_id"].isin(
    rejected_ids
).any()

assert not final["product_type"].isin(
    excluded_types
).any()

assert len(final) >= 2000

assert final["product_type"].nunique() >= 10

# 9. Export final files

outputs = {
    "pasa_final_analytical_dataset.csv": final,
    "pasa_final_excluded_records.csv": excluded,
    "pasa_final_audit_report.csv": audit_report,
    "pasa_final_dataset_report.csv": report
}

for filename, data in outputs.items():
    data.to_csv(
        BASE_DIR / filename,
        index=False,
        encoding="utf-8-sig"
    )

# 10. Display results

print("\n===== FINAL QUALITY AUDIT =====")
print(audit_report.to_string(index=False))

print("\n===== FINAL DATASET REPORT =====")
print(report.to_string(index=False))

print("\n===== FINAL DATASET SUMMARY =====")

print(f"Original records: {len(df):,}")
print(f"Excluded records: {len(excluded):,}")
print(f"Final records: {len(final):,}")
print(f"Product types: {final['product_type'].nunique()}")

print("\n===== VERIFICATION STATUS =====")
print(
    final["verification_status"]
    .value_counts()
    .to_string()
)

print("\n===== GENERATED FILES =====")

for filename in outputs:
    print(filename)

print("\nDataset finalization completed!")
