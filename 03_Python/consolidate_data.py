import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
raw = base / "Raw"
processed = base / "Processed"
processed.mkdir(parents=True, exist_ok=True)

files = sorted(raw.glob("*.csv"))
frames = [
    pd.read_csv(file, dtype={"Complaint ID": "string"})
    for file in files
]

combined = pd.concat(frames, ignore_index=True)
data_columns = combined.columns.tolist()

duplicate_rows = combined[
    combined.duplicated("Complaint ID", keep=False)
]

consistency = duplicate_rows.groupby("Complaint ID")[data_columns].nunique(
    dropna=False
)

conflicts = consistency.max(axis=1) > 1

if conflicts.any():
    print("STOP: Duplicate IDs contain conflicting complaint data.")
    print(consistency[conflicts])
    raise SystemExit(1)

cleaned = combined.drop_duplicates(
    subset="Complaint ID",
    keep="first"
)

cleaned = cleaned.sort_values("Date received").reset_index(drop=True)

output = processed / "JPMorgan_Complaints_Consolidated_Deduplicated.csv"
cleaned.to_csv(output, index=False)

print("Consolidation complete.")
print("Original rows:", f"{len(combined):,}")
print("Duplicate rows removed:", f"{len(combined) - len(cleaned):,}")
print("Final rows:", f"{len(cleaned):,}")
print("Unique complaint IDs:", f"{cleaned['Complaint ID'].nunique():,}")
print("Conflicting duplicate IDs:", int(conflicts.sum()))
print("Output:", output)
