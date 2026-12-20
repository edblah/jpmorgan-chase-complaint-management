import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
file = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"

df = pd.read_csv(file, low_memory=False)

print("\nDATASET OVERVIEW")
print("=" * 50)
print("Rows:", f"{len(df):,}")
print("Columns:", len(df.columns))

print("\nCOLUMN PROFILE")
print("=" * 50)

for column in df.columns:
    print(f"\nColumn: {column}")
    print("Data type:", df[column].dtype)
    print("Missing values:", f"{df[column].isna().sum():,}")
    print("Missing percentage:", f"{df[column].isna().mean() * 100:.2f}%")
    print("Unique values:", f"{df[column].nunique(dropna=True):,}")

    if df[column].nunique(dropna=True) <= 20:
        print("Values:")
        print(df[column].value_counts(dropna=False).to_string())

print("\nDATE COVERAGE")
print("=" * 50)
print("First complaint:", df["Date received"].min())
print("Last complaint:", df["Date received"].max())

print("\nPRODUCT DISTRIBUTION")
print("=" * 50)
print(df["Product"].value_counts(dropna=False).to_string())

