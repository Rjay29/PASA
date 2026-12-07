
import pandas as pd
from pathlib import Path

# ==========================================
# 1. CONFIGURATION
# ==========================================

from workspace_config import BASE_DIR

RANDOM_SEED = 42
AUDIT_SEED = 45

TARGET_TOTAL = 3000
MINIMUM_TOTAL = 2000
MINIMUM_PER_TYPE = 30
AUDIT_SIZE = 20

TARGETS = {
    "Notebook": 500,
    "Ballpoint Pen": 450,
    "Mechanical Pencil": 400,
    "Stapler": 400,
    "Binder": 325,
    "Pencil Case": 250,
    "Eraser": 150,
    "Gel Pen": 150,
    "Ruler": 100,
    "Scientific Calculator": 100,
    "Graphing Calculator": 100,
    "Highlighter": 75
}

VALIDATION_COLUMNS = [
    "is_relevant",
    "correct_product_type",
    "is_single_item",
    "price_plausible"
]

assert sum(TARGETS.values()) == TARGET_TOTAL

# ==========================================
# 2. LOAD DATASETS
# ==========================================

df = pd.read_csv(
    BASE_DIR / "pasa_refined_dataset.csv",
    dtype={"product_id": str}
)

verified_1 = pd.read_csv(
    BASE_DIR / "pasa_verified_validation_sample.csv",
    dtype={"product_id": str}
)

verified_2 = pd.read_csv(
    BASE_DIR / "pasa_verified_revalidation_sample.csv",
    dtype={"product_id": str}
)

verified = pd.concat(
    [verified_1, verified_2],
    ignore_index=True
)

for column in VALIDATION_COLUMNS:
    verified[column] = (
        verified[column]
        .astype("string")
        .str.strip()
        .str.lower()
    )

assert verified[VALIDATION_COLUMNS].isin(
    ["yes", "no", "uncertain"]
).all().all()

verified["accepted"] = (
    verified[VALIDATION_COLUMNS]
    .eq("yes")
    .all(axis=1)
)

# Reject conflicting or unsuccessful reviews.

rejected_ids = set(
    verified.loc[
        ~verified["accepted"],
        "product_id"
    ]
)

accepted_ids = set(
    verified.loc[
        verified["accepted"],
        "product_id"
    ]
) - rejected_ids

original_count = len(df)

# ==========================================
# 3. BASIC FILTERING
# ==========================================

df["price_usd"] = pd.to_numeric(
    df["price_usd"],
    errors="coerce"
)

df = df.dropna(
    subset=["product_id", "title", "price_usd"]
)

df = df[df["price_usd"] > 0].copy()

df = df.drop_duplicates(
    subset="product_id"
)

df = df[
    df["product_type"].isin(TARGETS)
].copy()

selected_input_count = len(df)

df["screening_reason"] = ""

# ==========================================
# 4. GENERAL SCREENING RULES
# ==========================================

GENERAL_RULES = {
    "Potential multipack": (
        r"\b(?:"
        r"pack\s+of\s+\d+|"
        r"set\s+of\s+\d+|"
        r"sold\s+as\s+\d+|"
        r"\d+\s*[- ]?\s*(?:pack|pk|pcs|pieces|count|ct)|"
        r"\d+\s*/\s*(?:pack|pk|box)|"
        r"\d+\s+per\s+(?:pack|box)|"
        r"multipack|bundle|bulk|"
        r"value\s+pack|assorted\s+set"
        r")\b"
    ),

    "Potential non-new condition": (
        r"\b(?:"
        r"refurbished|renewed|pre-owned|"
        r"secondhand|open box|used condition"
        r")\b"
    )
}

for reason, pattern in GENERAL_RULES.items():

    mask = df["title"].str.contains(
        pattern,
        case=False,
        regex=True,
        na=False
    )

    df.loc[
        mask,
        "screening_reason"
    ] += reason + "; "

# ==========================================
# 5. PRODUCT-SPECIFIC SCREENING
# ==========================================

PRODUCT_RULES = {

    "Notebook": (
        r"\b(?:"
        r"notebook computer|laptop|"
        r"notebook sleeve|notebook stand|"
        r"notebook bag|notebook charger|"
        r"notebook discs|binding discs|"
        r"notebook refill|refill paper|"
        r"replacement cover|notebook sticker"
        r")\b"
    ),

    "Ballpoint Pen": (
        r"\b(?:"
        r"pen refill|ink refill|refills|"
        r"replacement ink|pen holder|"
        r"pen stand|pen display|pen case"
        r")\b"
    ),

    "Mechanical Pencil": (
        r"\b(?:"
        r"lead refill|replacement lead|"
        r"pencil refill|lead refills|"
        r"replacement eraser|"
        r"pencil sharpener|pencil grip"
        r")\b"
    ),

    "Stapler": (
        r"\b(?:"
        r"staple remover|staple refill|"
        r"replacement staples|stapler parts|"
        r"surgical stapler|staple gun|"
        r"pneumatic stapler|upholstery stapler"
        r")\b"
    ),

    "Binder": (
        r"\b(?:"
        r"binder clips?|binder dividers?|"
        r"binder pockets?|binder refill|"
        r"binder rings?|binder attachment|"
        r"binding machine|sewing machine|"
        r"chest binder|sheet protectors?"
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

    "Eraser": (
        r"\b(?:"
        r"eraser refill|replacement eraser|"
        r"magic eraser|cleaning sponge|"
        r"whiteboard eraser|chalkboard eraser|"
        r"dry erase board|eraser holder"
        r")\b"
    ),

    "Gel Pen": (
        r"\b(?:"
        r"pen refill|gel refill|ink refill|"
        r"refills|replacement ink|"
        r"pen holder|pen stand"
        r")\b"
    ),

    "Ruler": (
        r"\b(?:"
        r"ruler holder|ruler sticker|"
        r"ruler tape|growth chart|"
        r"sewing ruler|quilting ruler|"
        r"ruler bookmark|ruler stencil"
        r")\b"
    ),

    "Highlighter": (
        r"\b(?:"
        r"makeup|cosmetic|face highlighter|"
        r"cheek|highlighter palette|"
        r"highlighter refill|replacement ink"
        r")\b"
    ),

    "Scientific Calculator": (
        r"\b(?:"
        r"hard case|calculator case|"
        r"calculator cover|calculator pouch|"
        r"screen protector|guidebook|"
        r"calculator manual|calculator guide|"
        r"replacement|calculator sticker"
        r")\b"
    ),

    "Graphing Calculator": (
        r"\b(?:"
        r"hard case|calculator case|"
        r"calculator cover|calculator pouch|"
        r"screen protector|guidebook|"
        r"calculator manual|calculator guide|"
        r"replacement|charging cable|"
        r"charger|calculator sticker"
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
        "screening_reason"
    ] += "Potential classification error; "

# ==========================================
# 6. REUSE HUMAN VERIFICATION
# ==========================================

df["verification_status"] = "Not individually verified"

human_accepted = df["product_id"].isin(
    accepted_ids
)

human_rejected = df["product_id"].isin(
    rejected_ids
)

# Previously accepted human assessments
# override automated keyword flags.

df.loc[
    human_accepted,
    "screening_reason"
] = ""

df.loc[
    human_accepted,
    "verification_status"
] = "Human verified"

df.loc[
    human_rejected,
    "screening_reason"
] += "Failed previous human validation; "

# ==========================================
# 7. SEPARATE ELIGIBLE AND FLAGGED PRODUCTS
# ==========================================

flagged = df[
    df["screening_reason"].ne("")
].copy()

eligible = df[
    df["screening_reason"].eq("")
].copy()

eligible["screening_status"] = (
    "Automated screening passed"
)

eligible.loc[
    eligible["product_id"].isin(accepted_ids),
    "screening_status"
] = "Human validation passed"

assert selected_input_count == (
    len(eligible) + len(flagged)
)

# ==========================================
# 8. CHECK PRODUCT TYPE AVAILABILITY
# ==========================================

available_counts = (
    eligible["product_type"].value_counts()
)

qualified_types = [
    product_type
    for product_type in TARGETS
    if available_counts.get(product_type, 0)
    >= MINIMUM_PER_TYPE
]

eligible = eligible[
    eligible["product_type"].isin(
        qualified_types
    )
].copy()

# ==========================================
# 9. STRATIFIED RANDOM SAMPLING
# ==========================================

samples = []

for product_type in qualified_types:

    group = eligible[
        eligible["product_type"].eq(
            product_type
        )
    ]

    target = TARGETS[product_type]

    sample = group.sample(
        n=min(target, len(group)),
        random_state=RANDOM_SEED
    )

    samples.append(sample)

if not samples:
    raise ValueError(
        "No product types meet the minimum count."
    )

final = pd.concat(
    samples,
    ignore_index=True
)

# ==========================================
# 10. REDISTRIBUTE UNFILLED QUOTAS
# ==========================================

# Allocate shortages across available types
# rather than filling everything with notebooks.

remaining_needed = TARGET_TOTAL - len(final)

remaining = eligible[
    ~eligible["product_id"].isin(
        final["product_id"]
    )
].copy()

while remaining_needed > 0 and not remaining.empty:

    additions = []

    current_counts = final[
        "product_type"
    ].value_counts()

    ordered_types = sorted(
        qualified_types,
        key=lambda t: current_counts.get(t, 0)
    )

    for product_type in ordered_types:

        if remaining_needed <= 0:
            break

        group = remaining[
            remaining["product_type"].eq(
                product_type
            )
        ]

        if group.empty:
            continue

        sample = group.sample(
            n=min(10, len(group), remaining_needed),
            random_state=RANDOM_SEED
        )

        additions.append(sample)

        remaining_needed -= len(sample)

    if not additions:
        break

    added = pd.concat(
        additions,
        ignore_index=True
    )

    final = pd.concat(
        [final, added],
        ignore_index=True
    )

    remaining = remaining[
        ~remaining["product_id"].isin(
            added["product_id"]
        )
    ]

# ==========================================
# 11. FINAL INTEGRITY CHECKS
# ==========================================

assert final["product_id"].is_unique
assert final["price_usd"].notna().all()
assert (final["price_usd"] > 0).all()
assert len(final) <= TARGET_TOTAL

assert not final["product_id"].isin(
    rejected_ids
).any()

# ==========================================
# 12. GENERATE FRESH QUALITY AUDIT
# ==========================================

previously_reviewed_ids = set(
    verified["product_id"]
)

audit_pool = final[
    ~final["product_id"].isin(
        previously_reviewed_ids
    )
].copy()

audit_samples = []

for product_type, group in audit_pool.groupby(
    "product_type"
):

    audit_samples.append(
        group.sample(
            n=min(AUDIT_SIZE, len(group)),
            random_state=AUDIT_SEED
        )
    )

audit_columns = [
    "product_id",
    "title",
    "product_type",
    "original_categories",
    "price_usd"
]

if audit_samples:
    audit = pd.concat(
        audit_samples,
        ignore_index=True
    )[audit_columns].copy()
else:
    audit = pd.DataFrame(columns=audit_columns)

for column in VALIDATION_COLUMNS:
    audit[column] = ""

audit["review_notes"] = ""

# ==========================================
# 13. GENERATE CURATION REPORT
# ==========================================

report = pd.DataFrame({
    "product_type": list(TARGETS.keys()),
    "target_records": list(TARGETS.values())
})

COUNT_SOURCES = {
    "input_records": df,
    "flagged_records": flagged,
    "eligible_records": eligible,
    "final_records": final,
    "audit_samples": audit
}

for column, source in COUNT_SOURCES.items():

    report[column] = (
        report["product_type"]
        .map(source["product_type"].value_counts())
        .fillna(0)
        .astype(int)
    )

report["target_difference"] = (
    report["final_records"]
    - report["target_records"]
)

report["meets_minimum_count"] = (
    report["final_records"]
    >= MINIMUM_PER_TYPE
)

# ==========================================
# 14. EXPORT OUTPUTS
# ==========================================

OUTPUTS = {
    "pasa_automated_eligible.csv": eligible,
    "pasa_automated_flagged.csv": flagged,
    "pasa_3000_candidate_dataset.csv": final,
    "pasa_final_quality_audit.csv": audit,
    "pasa_automated_curation_report.csv": report
}

for filename, data in OUTPUTS.items():

    data.to_csv(
        BASE_DIR / filename,
        index=False,
        encoding="utf-8-sig"
    )

# ==========================================
# 15. DISPLAY RESULTS
# ==========================================

print("\n===== AUTOMATED CURATION REPORT =====")
print(report.to_string(index=False))

print("\n===== DATASET SUMMARY =====")

print(f"Original records: {original_count:,}")
print(f"Selected input: {selected_input_count:,}")
print(f"Flagged records: {len(flagged):,}")
print(f"Eligible records: {len(eligible):,}")
print(f"Candidate records: {len(final):,}")
print(f"Product types: {final['product_type'].nunique()}")
print(f"Quality audit samples: {len(audit):,}")

print("\n===== VERIFICATION STATUS =====")

print(
    final["verification_status"]
    .value_counts()
    .to_string()
)

if len(final) >= TARGET_TOTAL:
    print("\nSUCCESS: Target of 3,000 reached!")

elif len(final) >= MINIMUM_TOTAL:
    print("\nMinimum dataset size reached.")

else:
    print("\nWARNING: Below minimum dataset size.")

print("\n===== GENERATED FILES =====")

for filename in OUTPUTS:
    print(filename)

print("\nAutomated curation completed!")
