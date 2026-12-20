import pandas as pd
from pathlib import Path
from openpyxl.styles import Font, Alignment, PatternFill

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management/02_Data"
source = base / "Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv"
output = base / "Processed/JPMorgan_Complaint_Data_Dictionary.xlsx"

df = pd.read_csv(source, low_memory=False)

definitions = {
    "Date received": ("Date the CFPB received the complaint.", "Datetime", "Analyze complaint volume and trends.", "Not necessarily when the original customer issue began."),
    "Product": ("Financial product category assigned by the CFPB.", "Text / Category", "Analyze complaints by financial product.", "Historical labels may differ due to taxonomy changes."),
    "Sub-product": ("More specific financial product classification, when available.", "Text / Category", "Segment complaints within product categories.", "May be blank or use historical labels."),
    "Issue": ("Primary issue category assigned by the CFPB.", "Text / Category", "Identify recurring consumer problems.", "Issue labels and definitions may change over time."),
    "Sub-issue": ("More detailed description of the complaint issue, when available.", "Text / Category", "Identify specific problem types.", "Frequently missing; missing does not mean no underlying problem."),
    "Company public response": ("Public response information provided by the company, when available.", "Text / Category", "Limited descriptive analysis of public responses.", "Nearly all records are blank."),
    "Company": ("Company identified by the CFPB as the complaint recipient.", "Text", "Document the organization in this case study.", "Constant value because the data is filtered to JPMORGAN CHASE & CO."),
    "State": ("State or jurisdiction associated with the complaint.", "Text / Geographic", "Analyze geographic complaint distribution.", "Some values are missing; 63 distinct values may include territories or other jurisdictions."),
    "ZIP code": ("ZIP code associated with the complaint.", "Text / Geographic", "Support geographic segmentation.", "Keep as text to preserve leading zeros; some values are missing."),
    "Tags": ("CFPB tags identifying certain consumer groups.", "Text / Category", "Explore patterns in tagged complaints.", "Sparse field; no tag does not establish that a consumer is not part of a group."),
    "Submitted via": ("Channel through which the consumer submitted the complaint to the CFPB.", "Text / Category", "Analyze CFPB submission channels.", "Not necessarily the bank's original customer-service channel."),
    "Date sent to company": ("Date the CFPB sent the complaint to the company.", "Datetime", "Examine time between CFPB receipt and transmission.", "Not the company's internal intake timestamp."),
    "Company response to consumer": ("Company response or resolution status recorded by the CFPB.", "Text / Category", "Analyze recorded complaint outcomes.", "Does not independently establish customer satisfaction or resolution quality."),
    "Timely response?": ("CFPB indicator showing whether the company provided a timely response.", "Text / Boolean-like", "Analyze CFPB-recorded timely and untimely responses.", "Not a precise measure of internal processing time or an assumed operational SLA."),
    "Complaint ID": ("Unique identifier assigned to the complaint by the CFPB.", "Identifier", "Identify records, validate uniqueness, and link tables.", "Treat as text in analytical systems; it is not a measure.")
}

rows = []

for column in df.columns:
    definition, data_type, use, caveat = definitions[column]
    missing = int(df[column].isna().sum())

    rows.append({
        "Field": column,
        "Business Definition": definition,
        "Suggested Data Type": data_type,
        "Observed Pandas Type": str(df[column].dtype),
        "Missing Values": missing,
        "Missing Percentage": round(missing / len(df) * 100, 2),
        "Unique Values": int(df[column].nunique(dropna=True)),
        "Intended Analytical Use": use,
        "Limitations / Notes": caveat
    })

dictionary = pd.DataFrame(rows)

with pd.ExcelWriter(output, engine="openpyxl") as writer:
    dictionary.to_excel(writer, sheet_name="Data Dictionary", index=False)
    ws = writer.sheets["Data Dictionary"]
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions

    widths = [30, 60, 24, 22, 16, 18, 15, 60, 70]
    for i, width in enumerate(widths, start=1):
        ws.column_dimensions[chr(64 + i)].width = width

    for cell in ws[1]:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = PatternFill("solid", fgColor="243B53")
        cell.alignment = Alignment(vertical="top", wrap_text=True)

    for row in ws.iter_rows(min_row=2):
        for cell in row:
            cell.alignment = Alignment(vertical="top", wrap_text=True)

print("Data dictionary created successfully.")
print("Fields documented:", len(dictionary))
print("Output:", output)
