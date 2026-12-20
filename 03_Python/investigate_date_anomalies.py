import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
source = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"

df = pd.read_csv(source, low_memory=False)

df["Date received"] = pd.to_datetime(df["Date received"], utc=True)
df["Date sent to company"] = pd.to_datetime(df["Date sent to company"], utc=True)

df["Transmission lag days"] = (
    df["Date sent to company"] - df["Date received"]
).dt.total_seconds() / 86400

anomalies = df[df["Transmission lag days"] < 0].copy()
anomalies["Received year"] = anomalies["Date received"].dt.year

print("\nNEGATIVE TRANSMISSION DATE INVESTIGATION")
print("=" * 60)

print("\nTotal negative intervals:", len(anomalies))

print("\nNegative intervals by year")
print(anomalies.groupby("Received year").size().to_string())

print("\nMost common negative interval lengths (rounded to hours)")
anomalies["Negative hours"] = (
    anomalies["Transmission lag days"].abs() * 24
).round(0)

print(anomalies["Negative hours"].value_counts().head(15).to_string())

print("\nSample of 20 affected records")
print(
    anomalies[
        ["Complaint ID", "Date received", "Date sent to company",
         "Product", "Issue", "Transmission lag days"]
    ].head(20).to_string(index=False)
)

print("\nNegative interval summary by year")
print(
    anomalies.groupby("Received year")["Transmission lag days"]
    .agg(["count", "min", "median", "max"])
    .round(2)
    .to_string()
)
