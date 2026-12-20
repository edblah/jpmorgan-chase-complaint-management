import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
source = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"

df = pd.read_csv(source, low_memory=False)

print("\nPRODUCT CATEGORY ANALYSIS")
print("=" * 65)

print("\nOriginal CFPB product categories")
product_summary = (
    df.groupby("Product")
    .agg(
        Complaint_Count=("Complaint ID", "count"),
        Unique_Issues=("Issue", "nunique"),
        First_Received=("Date received", "min"),
        Last_Received=("Date received", "max")
    )
    .sort_values("Complaint_Count", ascending=False)
)

product_summary["Percentage"] = (
    product_summary["Complaint_Count"] / len(df) * 100
).round(2)

print(product_summary.to_string())

print("\nTotal product categories:", df["Product"].nunique())
print("Total complaints:", len(df))

print("\nSub-product categories by original product")
subproducts = (
    df.groupby(["Product", "Sub-product"], dropna=False)
    .size()
    .reset_index(name="Complaint_Count")
    .sort_values(["Product", "Complaint_Count"], ascending=[True, False])
)

for product, group in subproducts.groupby("Product", dropna=False):
    print(f"\n{product}")
    print(group[["Sub-product", "Complaint_Count"]].to_string(index=False))

output = base / "Processed/JPMorgan_Product_Category_Analysis.xlsx"

with pd.ExcelWriter(output, engine="openpyxl") as writer:
    product_summary.to_excel(writer, sheet_name="Product Summary")
    subproducts.to_excel(writer, sheet_name="Subproduct Detail", index=False)

print("\nExcel analysis saved to:", output)
