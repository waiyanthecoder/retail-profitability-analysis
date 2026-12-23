from pathlib import Path
import pandas as pd

# Define project directories
BASE_DIR = Path(__file__).resolve().parent.parent

RAW_DIR = BASE_DIR / "data" / "raw"
PROCESSED_DIR = BASE_DIR / "data" / "processed"

# Define source file
SOURCE_FILE = RAW_DIR / "sample_-_superstore.xls"

# Load Excel worksheets
orders = pd.read_excel(SOURCE_FILE, sheet_name="Orders", engine="calamine")
returns = pd.read_excel(SOURCE_FILE, sheet_name="Returns", engine="calamine")
people = pd.read_excel(SOURCE_FILE, sheet_name="People", engine="calamine")

# Display dataset dimensions
print("Orders:", orders.shape)
print("Returns:", returns.shape)
print("People:", people.shape)

# Inspect Orders dataset
print("\n--- Orders Dataset Information ---")
orders.info()

# Preview the first five records
print("\n--- First Five Records ---")
print(orders.head())

# Check missing values
print("\n--- Missing Values ---")
print(orders.isnull().sum())

# Check duplicate Row IDs
print("\n--- Duplicate Row IDs ---")
print(orders["Row ID"].duplicated().sum())

# Investigate postal code data types
print("\n--- Postal Code Data Types ---")
print(orders["Postal Code"].apply(type).value_counts())

# Inspect countries
print("\n--- Country Distribution ---")
print(orders["Country/Region"].value_counts())

# Preview postal codes by country
print("\n--- Postal Code Samples ---")
print(
    orders.groupby("Country/Region")["Postal Code"]
    .head(5)
)





# Standardize postal codes
orders["Postal Code"] = (
    orders["Postal Code"]
    .astype("string")
    .str.strip()
)

# Identify United States records
us_mask = orders["Country/Region"] == "United States"

# Identify short numeric US postal codes
short_us_codes = (
    us_mask
    & orders["Postal Code"].str.fullmatch(r"[0-9]{1,4}", na=False)
)

print("\nPostal codes requiring correction:")
print(short_us_codes.sum())

# Restore missing leading zeros
orders.loc[short_us_codes, "Postal Code"] = (
    orders.loc[short_us_codes, "Postal Code"].str.zfill(5)
)




# Validate postal code transformation
print("\n--- Postal Code Validation ---")

print("Data type:", orders["Postal Code"].dtype)

print("US postal code lengths:")
print(
    orders.loc[us_mask, "Postal Code"]
    .str.len()
    .value_counts()
)

print("Corrected postal code samples:")
print(
    orders.loc[short_us_codes, ["City", "Postal Code"]]
    .head(10)
)

print("Total records:", len(orders))


# Standardize column names for PostgreSQL
def standardize_columns(df):
    df.columns = (
        df.columns
        .str.strip()
        .str.lower()
        .str.replace(r"[^a-z0-9]+", "_", regex=True)
        .str.strip("_")
    )

    return df

orders = standardize_columns(orders)
returns = standardize_columns(returns)
people = standardize_columns(people)



# Validate standardized column names
print("\n--- Standardized Column Names ---")

print("\nOrders:")
print(orders.columns.tolist())

print("\nReturns:")
print(returns.columns.tolist())

print("\nPeople:")
print(people.columns.tolist())

# Check for duplicate column names
print("\n--- Duplicate Column Names ---")
print("Orders:", orders.columns.duplicated().sum())
print("Returns:", returns.columns.duplicated().sum())
print("People:", people.columns.duplicated().sum())



# Validate date columns
print("\n--- Date Validation ---")

print("Earliest order date:", orders["order_date"].min())
print("Latest order date:", orders["order_date"].max())

print("Earliest ship date:", orders["ship_date"].min())
print("Latest ship date:", orders["ship_date"].max())

# Identify invalid shipping sequences
invalid_shipping = orders["ship_date"] < orders["order_date"]

print("Invalid shipping records:", invalid_shipping.sum())

# Calculate processing time
processing_days = (
    orders["ship_date"] - orders["order_date"]
).dt.days

print("Minimum processing days:", processing_days.min())
print("Maximum processing days:", processing_days.max())
print("Average processing days:", round(processing_days.mean(), 2))



# Create processed directory
PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

# Store datasets in a dictionary
datasets = {
    "orders": orders,
    "returns": returns,
    "people": people
}

# Export datasets to CSV
print("\n--- Exporting CSV Files ---")

for name, df in datasets.items():

    output_file = PROCESSED_DIR / f"{name}.csv"

    df.to_csv(
        output_file,
        index=False,
        encoding="utf-8",
        date_format="%Y-%m-%d"
    )

    print(f"{name}.csv exported successfully: {len(df)} rows")

print("\nData preparation completed successfully.")




# Validate exported CSV files
print("\n--- CSV Validation ---")

for name, df in datasets.items():

    csv_file = PROCESSED_DIR / f"{name}.csv"

    exported_df = pd.read_csv(
        csv_file,
        encoding="utf-8",
        dtype="string",
        keep_default_na=False
    )

    print(f"\nDataset: {name}")
    print("Original shape:", df.shape)
    print("Exported shape:", exported_df.shape)
    print("Shape matches:", df.shape == exported_df.shape)
    print("Columns match:", df.columns.equals(exported_df.columns))



# Validate exported orders
exported_orders = pd.read_csv(
    PROCESSED_DIR / "orders.csv",
    dtype={"postal_code": "string"},
    keep_default_na=False
)

print("\n--- Financial Validation ---")
print("Total Sales:", round(exported_orders["sales"].sum(), 2))
print("Total Profit:", round(exported_orders["profit"].sum(), 2))

print("\n--- Postal Code Validation ---")
print(
    exported_orders.loc[
        exported_orders["city"] == "Linden",
        ["city", "postal_code"]
    ].head()
)




# Automated data integrity checks
print("\n--- Data Integrity Checks ---")

if len(orders) != len(exported_orders):
    raise ValueError("Order row count mismatch")

if exported_orders["row_id"].duplicated().any():
    raise ValueError("Duplicate Row IDs detected")

if not exported_orders["postal_code"].equals(
    orders["postal_code"]
):
    raise ValueError("Postal codes changed during export")

if round(orders["sales"].sum(), 2) != round(
    exported_orders["sales"].sum(), 2
):
    raise ValueError("Total sales mismatch")

if round(orders["profit"].sum(), 2) != round(
    exported_orders["profit"].sum(), 2
):
    raise ValueError("Total profit mismatch")

print("All data integrity checks passed.")