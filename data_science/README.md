# PASA Retail Price Insights — Data Science

## 1. Project Overview

PASA is a campus-based marketplace that allows students to sell,
swap, or give away school-related items.

Retail Price Insights extends the original PASA application with
descriptive statistical analysis of historical retail listing prices
for selected school supplies.

The feature provides statistical references rather than automated
secondhand price predictions or selling price recommendations.

## 2. Objectives

- Identify school-related products from an existing public dataset.
- Clean, screen, categorize, and validate relevant product records.
- Analyze historical retail price distributions using descriptive statistics.
- Establish transparent criteria for displaying product price insights.
- Integrate the resulting statistical references into PASA.
- Provide a reproducible statistical analysis workflow.

## 3. Dataset

- Source: Amazon Reviews 2023
- Provider: McAuley Lab
- Category: Office Products
- Source website: https://amazon-reviews-2023.github.io/
- Original file: meta_Office_Products.jsonl.gz
- Currency: USD
- Price basis: Historical retail listing prices

No surveys or additional primary data collection were conducted.

Individual product records and validation files are excluded from
the public repository because redistribution permission has not
been established. Users must obtain the source data independently
and comply with the provider's applicable conditions.

## 4. Data Processing

The processing workflow includes:

1. School-related product extraction.
2. Missing-price and duplicate removal.
3. Product categorization and relevance screening.
4. Accessory, bulk-item, and outlier screening.
5. Sample-based human validation.
6. Targeted refinement and automated curation.
7. Final quality audit and analytical dataset preparation.
8. Exploratory data analysis.
9. Statistical reference generation.
10. Flutter application integration.

Product counts reflect the curated sampling design and should not
be interpreted as market demand or product popularity.

## 5. Final Analytical Dataset

| Metric | Value |
|---|---:|
| Initially extracted records | 76,337 |
| Extracted records with valid prices | 29,877 |
| Cleaned candidate records | 16,282 |
| Refined candidate records | 15,415 |
| Curated candidate records | 3,000 |
| Final analytical records | 2,719 |
| Human-verified retained records | 300 |
| Automatically screened retained records | 2,419 |
| Analyzed product types | 10 |
| Application-eligible product types | 4 |
| Application-supporting records | 842 |
| Human-verified supporting records | 181 |

The final dataset contains no missing prices or duplicate product IDs.

## 6. Statistical Methods

The analysis uses:

- Record counts and percentages
- Minimum and maximum
- Arithmetic mean
- Median
- First quartile (Q1)
- Third quartile (Q3)
- Interquartile range (IQR)
- Standard deviation
- Coefficient of variation
- Verified-subset median comparison

The median represents the central historical price reference.
Q1 and Q3 describe the middle 50 percent of the observed prices.

The interquartile range is calculated as:

    IQR = Q3 - Q1

The absolute median difference percentage is calculated as:

    |Full median - Verified median| / Full median * 100

## 7. Application Eligibility Criteria

A product type is eligible for display when:

- It contains at least 30 human-verified retained records.
- Its absolute median difference does not exceed 10 percent.

These are project-defined screening criteria, not established
statistical confidence thresholds.

The verified subset overlaps with the full analytical dataset.
The comparison is a sensitivity check rather than independent
external validation.

## 8. Application Price References

All prices are expressed in USD.

| Product Type | Records | Verified | Q1 | Median | Q3 |
|---|---:|---:|---:|---:|---:|
| Graphing Calculator | 96 | 49 | 73.74 | 99.99 | 139.49 |
| Scientific Calculator | 100 | 53 | 15.02 | 20.45 | 29.24 |
| Pencil Case | 249 | 39 | 9.95 | 11.99 | 15.99 |
| Mechanical Pencil | 397 | 40 | 6.99 | 9.99 | 17.00 |

Six additional product types were analyzed but excluded from
application display because they did not meet both criteria.

## 9. Application Integration

The Python analysis generates a structured JSON file containing
the statistical references and dataset metadata.

Flutter loads the JSON through PriceInsightService and displays
the results using the Retail Price Insights interface.

The feature is accessible through:

- The Insights navigation tab.
- The View Retail Price Insights button in the Sell item form.

The feature does not modify listing prices, perform live currency
conversion, or require additional Supabase database tables.

## 10. Repository Structure

    data_science/
        datasets/       Local datasets; excluded from Git
        scripts/        Python processing and analysis scripts
        reports/        Aggregate statistical reports
        visualizations/ Exploratory data analysis charts
        requirements.txt
        README.md

The Flutter application asset is located at:

    assets/data/pasa_price_insights.json

## 11. Python Environment

The analysis was executed using Python 3.12.10.

Install the recorded dependencies from the repository root:

    python -m pip install -r data_science/requirements.txt

The original environment passed pip check. Installation in a
fresh Python environment has not yet been independently tested.

## 12. Statistical Reproduction

The processing scripts use the PASA_DATA_DIR environment variable
to locate their input and output files.

The default workspace is:

    data_science/datasets/workspace

To reproduce the statistical results, obtain the exact final
analytical dataset used by the project and place the following
file inside the local workspace:

    pasa_final_analytical_dataset.csv

From the repository root, run:

    python data_science/scripts/exploratory_data_analysis.py
    python data_science/scripts/generate_price_references.py

The generated files are stored in:

    data_science/datasets/workspace/EDA_Results/
    data_science/datasets/workspace/Price_Insights/

The reproduced JSON was compared with the Flutter asset and
produced an exact match in parsed JSON content.

Full reproduction from the raw source also requires the original
compressed metadata and the three human-verified annotation files.

The preprocessing scripts are provided, but full raw-data
reproduction has not been rerun after repository reorganization.

## 13. Testing

The application passed 55 automated Flutter tests:

- 30 price insight model, service, and consistency tests
- 10 price insight widget tests
- 15 existing PASA tests

Flutter static analysis reported no errors or warnings, with
31 informational diagnostics remaining.

Manual application verification was performed using Chrome.

Run the automated tests using:

    flutter test --reporter expanded

## 14. Limitations

- Historical Amazon listing prices do not represent current
  Philippine retail prices.
- The dataset is not a dedicated secondhand marketplace dataset.
- Prices do not necessarily represent completed transactions.
- Product condition and package quantities may vary.
- Automated screening may retain incorrectly categorized products.
- Outlier screening may reduce representation of extreme prices.
- Curated sampling limits population-level generalization.
- Human verification covers a subset of the retained records.
- The eligibility criteria do not establish predictive accuracy.
- Native Android execution has not yet been verified.

The feature should be interpreted as an educational historical
price reference, not a secondhand pricing recommendation.

## 15. Attribution

Original PASA application:
https://github.com/Rjay29/PASA

Data Science extension:
https://github.com/onlymarkive/PASA-DS

Dataset:
Amazon Reviews 2023, McAuley Lab.
https://amazon-reviews-2023.github.io/
