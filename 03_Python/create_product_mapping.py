import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management"
source = base / "02_Data/Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"
output = base / "02_Data/Processed/JPMorgan_Product_Mapping.xlsx"

df = pd.read_csv(source, low_memory=False)

mapping = (
    df.groupby(["Product", "Sub-product"], dropna=False)
    .size()
    .reset_index(name="Complaint Count")
    .sort_values(["Product", "Sub-product"], na_position="last")
)

mapping["Standardized Product"] = ""
mapping["Standardized Sub-product"] = ""
mapping["Project Scope"] = ""
mapping["Mapping Rationale"] = ""
mapping["Review Required"] = "Yes"

mapping.to_excel(output, index=False)

print("Product mapping workbook created.")
print(f"Original product/sub-product combinations: {len(mapping):,}")
print(f"Output: {output}")
print("\nNext, we will classify the combinations using the actual values in this workbook.")
