import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
source = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"

df = pd.read_csv(source, low_memory=False)

df["Date received"] = pd.to_datetime(
    df["Date received"], errors="coerce", utc=True
)
df["Date sent to company"] = pd.to_datetime(
    df["Date sent to company"], errors="coerce", utc=True
)

df["Received Eastern"] = df["Date received"].dt.tz_convert("America/New_York")
df["Sent Eastern"] = df["Date sent to company"].dt.tz_convert("America/New_York")

df["CFPB transmission calendar days"] = (
    df["Sent Eastern"].dt.date.astype(str).pipe(pd.to_datetime)
    - df["Received Eastern"].dt.date.astype(str).pipe(pd.to_datetime)
).dt.days

print("\nFINAL DATE AND IDENTIFIER VALIDATION")
print("=" * 55)

print("\nComplaint IDs")
print("Missing IDs:", df["Complaint ID"].isna().sum())
print("Duplicate IDs:", df["Complaint ID"].duplicated().sum())
print("Unique IDs:", df["Complaint ID"].nunique())

print("\nDate validation")
print("Invalid received dates:", df["Date received"].isna().sum())
print("Invalid transmission dates:", df["Date sent to company"].isna().sum())

print("\nEastern calendar-date comparison")
print("Earlier transmission dates:",
      (df["CFPB transmission calendar days"] < 0).sum())
print("Same-day transmission:",
      (df["CFPB transmission calendar days"] == 0).sum())
print("Later transmission dates:",
      (df["CFPB transmission calendar days"] > 0).sum())

print("\nCalendar-day interval statistics")
print(df["CFPB transmission calendar days"].describe().round(2))

print("\nValidation complete.")
