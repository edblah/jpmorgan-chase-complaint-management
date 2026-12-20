import pandas as pd
from pathlib import Path

base = Path.home() / "Downloads/JPMorgan-Chase-Complaint-Management"
source = base / "02_Data/Processed/JPMorgan_Product_Mapping.xlsx"
output = source

df = pd.read_excel(source)

def classify(product, sub):
    missing = pd.isna(sub)
    sub_text = "" if missing else str(sub).strip()

    standardized = ""
    standardized_sub = sub_text
    scope = "Secondary"
    rationale = ""
    review = "No"

    # Checking and savings accounts
    if product in ["Bank account or service", "Checking or savings account"]:
        if sub_text in ["Checking account", "Savings account"]:
            standardized = "Checking and Savings Accounts"
            scope = "Primary"
            rationale = "Identified checking or savings account."
        elif sub_text in [
            "(CD) Certificate of deposit",
            "CD (Certificate of Deposit)",
            "Cashing a check without an account",
            "Other bank product/service",
            "Other banking product or service"
        ]:
            standardized = "Other Banking Services"
            rationale = "Related banking service, but not specifically a checking or savings account."
        elif missing:
            standardized = "Checking and Savings Accounts"
            standardized_sub = "Unspecified banking product"
            scope = "Primary"
            rationale = "Original CFPB product identifies the account family, but the sub-product is missing."

    # Consumer loans, including vehicle loans and leases
    elif product == "Consumer Loan":
        if sub_text in ["Vehicle loan", "Vehicle lease"]:
            standardized = "Auto Loans and Leases"
            scope = "Primary"
            rationale = "Vehicle-specific sub-product identifies an auto loan or lease."
        else:
            standardized = "Other Consumer Loans"
            rationale = "Non-vehicle consumer lending product; retained as secondary context."

    elif product == "Vehicle loan or lease":
        standardized = "Auto Loans and Leases"
        scope = "Primary"
        standardized_sub = {
            "Loan": "Vehicle Loan",
            "Lease": "Vehicle Lease"
        }.get(sub_text, sub_text)
        rationale = "CFPB product explicitly identifies a vehicle loan or lease."

    # Credit cards
    elif product == "Credit card":
        standardized = "Credit Cards"
        scope = "Primary"
        if missing:
            standardized_sub = "Unspecified credit card product"
            rationale = "Original CFPB product identifies a credit card; sub-product is missing."
        else:
            rationale = "CFPB product identifies a credit card."

    elif product == "Credit card or prepaid card":
        if sub_text in [
            "General-purpose prepaid card",
            "Gift card",
            "Government benefit card",
            "Payroll card",
            "Student prepaid card"
        ]:
            standardized = "Prepaid Cards"
            rationale = "Sub-product identifies a prepaid or stored-value card."
        else:
            standardized = "Credit Cards"
            scope = "Primary"
            rationale = "Sub-product identifies a credit card, including store credit cards."

    # Credit reporting
    elif product in [
        "Credit reporting",
        "Credit reporting or other personal consumer reports",
        "Credit reporting, credit repair services, or other personal consumer reports"
    ]:
        standardized = "Credit Reporting and Credit Repair"
        if missing:
            standardized_sub = "Unspecified credit reporting product"
            rationale = "Original product identifies credit reporting, but the sub-product is missing."
        else:
            rationale = "Complaint concerns credit reporting or a related credit repair service."

    # Debt collection: do not reclassify based on the underlying debt
    elif product == "Debt collection":
        standardized = "Debt Collection"
        if sub_text == "I do not know":
            standardized_sub = "Underlying debt type unknown"
            rationale = "Complaint concerns debt collection; underlying debt type was not identified."
        else:
            rationale = "Complaint concerns debt collection; underlying debt type is retained separately."

    # Debt and credit management services
    elif product == "Debt or credit management":
        standardized = "Debt and Credit Management Services"
        rationale = "Complaint concerns a debt management, debt settlement, credit repair, or related service."

    # Money transfers and other money services
    elif product in [
        "Money transfer, virtual currency, or money service",
        "Money transfers"
    ]:
        if sub_text in [
            "Domestic (US) money transfer",
            "International money transfer",
            "Mobile or digital wallet",
            "Money order",
            "Money order, traveler's check or cashier's check",
            "Traveler's check or cashier's check"
        ]:
            standardized = "Money Transfers and Payment Services"
            scope = "Primary"
            rationale = "Sub-product identifies a transfer, digital wallet, money order, or payment instrument."
        else:
            standardized = "Other Money Services"
            rationale = "Related financial service, but not classified as a core money transfer or payment service."

    elif product == "Other financial service":
        standardized = "Other Money Services"
        rationale = "CFPB identifies a related financial service outside the primary project categories."

    # Mortgages
    elif product == "Mortgage":
        standardized = "Mortgages"
        scope = "Primary"
        rationale = "CFPB product identifies a mortgage or home-equity lending product."

    # Payday and other non-auto consumer credit
    elif product in [
        "Payday loan",
        "Payday loan, title loan, or personal loan",
        "Payday loan, title loan, personal loan, or advance loan"
    ]:
        standardized = "Other Consumer Credit Products"
        if missing:
            standardized_sub = "Unspecified payday loan product"
            rationale = "Original product identifies a payday loan, but the sub-product is missing."
        else:
            rationale = "Non-auto consumer credit product retained as secondary context."

    # Prepaid cards
    elif product == "Prepaid card":
        standardized = "Prepaid Cards"
        rationale = "CFPB product identifies a prepaid or stored-value card."

    # Student loans
    elif product == "Student loan":
        standardized = "Student Loans"
        rationale = "CFPB product identifies a student loan or servicing product."

    else:
        standardized = "Unclassified - Review Required"
        standardized_sub = "Unclassified"
        rationale = "No classification rule was defined for this original product."
        review = "Yes"

    return pd.Series([
        standardized,
        standardized_sub,
        scope,
        rationale,
        review
    ])

df[
    [
        "Standardized Product",
        "Standardized Sub-product",
        "Project Scope",
        "Mapping Rationale",
        "Review Required"
    ]
] = df.apply(
    lambda row: classify(row["Product"], row["Sub-product"]),
    axis=1
)

df.to_excel(output, index=False)

print("Product mapping completed.")
print(f"Original combinations: {len(df):,}")
print(f"Unclassified combinations: {(df['Standardized Product'] == 'Unclassified - Review Required').sum():,}")
print(f"Combinations flagged for review: {(df['Review Required'] == 'Yes').sum():,}")
print("\nComplaint counts by standardized product:")
print(
    df.groupby("Standardized Product")["Complaint Count"]
    .sum()
    .sort_values(ascending=False)
    .to_string()
)
print(f"\nUpdated workbook: {output}")
