import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
source = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"

df = pd.read_csv(source, low_memory=False)

df["Date received"] = pd.to_datetime(df["Date received"], utc=True)
df["Date sent to company"] = pd.to_datetime(df["Date sent to company"], utc=True)

df["Received calendar date"] = df["Date received"].dt.date
df["Sent calendar date"] = df["Date sent to company"].dt.date

df["Calendar date difference"] = (
    pd.to_datetime(df["Sent calendar date"]) -
    pd.to_datetime(df["Received calendar date"])
).dt.days

print("\nCALENDAR DATE VALIDATION")
print("=" * 55)

print("\nCalendar date comparison")
print("Same calendar date:",
      (df["Calendar date difference"] == 0).sum())
print("Sent on a later calendar date:",
      (df["Calendar date difference"] > 0).sum())
print("Sent on an earlier calendar date:",
      (df["Calendar date difference"] < 0).sum())

print("\nEarlier calendar dates by year")
earlier = df[df["Calendar date difference"] < 0].copy()
earlier["Received year"] = earlier["Date received"].dt.year
print(earlier.groupby("Received year").size().to_string())

print("\nRecords with earlier calendar dates")
print(
    earlier[
        ["Complaint ID", "Date received", "Date sent to company",
         "Product", "Issue", "Calendar date difference"]
    ].head(15).to_string(index=False)
)
