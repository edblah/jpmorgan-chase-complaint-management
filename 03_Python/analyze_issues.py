import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management"

source = base / "02_Data/Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"
mapping_file = base / "02_Data/Processed/JPMorgan_Product_Mapping.xlsx"
output = base / "02_Data/Processed/JPMorgan_Issue_Analysis.xlsx"

df = pd.read_csv(source, low_memory=False)
mapping = pd.read_excel(mapping_file)

# Attach standardized product classifications.
df = df.merge(
    mapping[
        [
            "Product",
            "Sub-product",
            "Standardized Product",
            "Project Scope"
        ]
    ],
    on=["Product", "Sub-product"],
    how="left",
    validate="many_to_one"
)

if df["Standardized Product"].isna().any():
    raise ValueError("Some complaints do not have a standardized product.")

primary_products = [
    "Checking and Savings Accounts",
    "Credit Cards",
    "Mortgages",
    "Money Transfers and Payment Services",
    "Auto Loans and Leases"
]

primary = df[df["Standardized Product"].isin(primary_products)].copy()

# 1. Overall issue summary.
overall_issues = (
    df.groupby("Issue")
    .size()
    .reset_index(name="Complaint Count")
    .sort_values("Complaint Count", ascending=False)
)

overall_issues["Percentage"] = (
    overall_issues["Complaint Count"] / len(df) * 100
).round(2)

overall_issues["Cumulative Percentage"] = (
    overall_issues["Complaint Count"].cumsum() / len(df) * 100
).round(2)

# 2. Issues within each primary product.
primary_issues = (
    primary.groupby(["Standardized Product", "Issue"])
    .size()
    .reset_index(name="Complaint Count")
    .sort_values(
        ["Standardized Product", "Complaint Count"],
        ascending=[True, False]
    )
)

primary_issues["Product Total"] = (
    primary_issues.groupby("Standardized Product")["Complaint Count"]
    .transform("sum")
)

primary_issues["Percentage Within Product"] = (
    primary_issues["Complaint Count"] /
    primary_issues["Product Total"] * 100
).round(2)

primary_issues["Rank Within Product"] = (
    primary_issues.groupby("Standardized Product")["Complaint Count"]
    .rank(method="dense", ascending=False)
    .astype(int)
)

# 3. Sub-issues within each primary product.
primary_subissues = (
    primary.dropna(subset=["Sub-issue"])
    .groupby(["Standardized Product", "Sub-issue"])
    .size()
    .reset_index(name="Complaint Count")
    .sort_values(
        ["Standardized Product", "Complaint Count"],
        ascending=[True, False]
    )
)

primary_subissues["Complaints with Recorded Sub-issue"] = (
    primary_subissues.groupby("Standardized Product")["Complaint Count"]
    .transform("sum")
)

primary_subissues["Percentage of Complaints with Recorded Sub-issue"] = (
    primary_subissues["Complaint Count"] /
    primary_subissues["Complaints with Recorded Sub-issue"] * 100
).round(2)

# 4. Issue by standardized product cross-tabulation.
issue_product = pd.crosstab(
    df["Issue"],
    df["Standardized Product"]
)

issue_product["Grand Total"] = issue_product.sum(axis=1)
issue_product = issue_product.sort_values(
    "Grand Total", ascending=False
)

# 5. Data quality summary.
quality_rows = []

for product in sorted(df["Standardized Product"].unique()):
    subset = df[df["Standardized Product"] == product]

    quality_rows.append({
        "Standardized Product": product,
        "Complaint Count": len(subset),
        "Unique Issues": subset["Issue"].nunique(),
        "Missing Issues": subset["Issue"].isna().sum(),
        "Unique Sub-Issues": subset["Sub-issue"].nunique(),
        "Missing Sub-Issues": subset["Sub-issue"].isna().sum(),
        "Sub-Issue Missing Percentage": round(
            subset["Sub-issue"].isna().mean() * 100, 2
        )
    })

quality = pd.DataFrame(quality_rows)

quality.loc[len(quality)] = {
    "Standardized Product": "TOTAL",
    "Complaint Count": len(df),
    "Unique Issues": df["Issue"].nunique(),
    "Missing Issues": df["Issue"].isna().sum(),
    "Unique Sub-Issues": df["Sub-issue"].nunique(),
    "Missing Sub-Issues": df["Sub-issue"].isna().sum(),
    "Sub-Issue Missing Percentage": round(
        df["Sub-issue"].isna().mean() * 100, 2
    )
}

# Export workbook.
with pd.ExcelWriter(output, engine="openpyxl") as writer:
    overall_issues.to_excel(
        writer, sheet_name="Overall Issue Summary", index=False
    )
    primary_issues.to_excel(
        writer, sheet_name="Primary Product Issues", index=False
    )
    primary_subissues.to_excel(
        writer, sheet_name="Primary Product Sub-Issues", index=False
    )
    issue_product.to_excel(
        writer, sheet_name="Issue by Product"
    )
    quality.to_excel(
        writer, sheet_name="Issue Data Quality", index=False
    )

print("Issue analysis workbook created.")
print(f"Total source complaints: {len(df):,}")
print(f"Primary-scope complaints: {len(primary):,}")
print(f"Overall issue categories: {len(overall_issues):,}")
print(f"Primary-product issue combinations: {len(primary_issues):,}")
print(f"Primary-product sub-issue combinations: {len(primary_subissues):,}")
print(f"Output: {output}")

