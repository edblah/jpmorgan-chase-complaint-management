import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
source = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"

df = pd.read_csv(source, low_memory=False)

df["Date received"] = pd.to_datetime(df["Date received"], utc=True)
df["Date sent to company"] = pd.to_datetime(df["Date sent to company"], utc=True)

df["Received Eastern"] = df["Date received"].dt.tz_convert("America/New_York")
df["Sent Eastern"] = df["Date sent to company"].dt.tz_convert("America/New_York")

df["Eastern date difference"] = (
    df["Sent Eastern"].dt.date.astype(str).pipe(pd.to_datetime) -
    df["Received Eastern"].dt.date.astype(str).pipe(pd.to_datetime)
).dt.days

print("\nEASTERN TIME DATE VALIDATION")
print("=" * 55)

print("\nEastern calendar date comparison")
print("Same date:", (df["Eastern date difference"] == 0).sum())
print("Sent on later date:", (df["Eastern date difference"] > 0).sum())
print("Sent on earlier date:", (df["Eastern date difference"] < 0).sum())

print("\nEarlier Eastern dates by year")
earlier = df[df["Eastern date difference"] < 0].copy()
earlier["Received year"] = earlier["Date received"].dt.year
print(earlier.groupby("Received year").size().to_string())

print("\nMost common UTC transmission times")
print(
    df["Date sent to company"].dt.strftime("%H:%M:%S")
    .value_counts()
    .head(10)
    .to_string()
)

print("\nSample of remaining earlier Eastern dates")
print(
    earlier[
        ["Complaint ID", "Date received", "Date sent to company",
         "Received Eastern", "Sent Eastern", "Product"]
    ].head(15).to_string(index=False)
)
