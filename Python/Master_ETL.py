
import pandas as pd
import pyodbc
import re
from pathlib import Path
from datetime import datetime

# ==========================================
# 1. PROJECT CONFIGURATION
# ==========================================

PROJECT_DIR = Path(
    r"C:\Users\Admin\Desktop\Data Engineer Projects\Ecommerce_Intelligence_Engine"
)

DATA_DIR = PROJECT_DIR / "data" 

SERVER_NAME = "DESKTOP-HOQ1B4J"
DATABASE_NAME = "EcommerceDB"

BATCH_SIZE = 2000

CONNECTION_STRING = (
    "DRIVER={ODBC Driver 17 for SQL Server};"
    f"SERVER={SERVER_NAME};"
    f"DATABASE={DATABASE_NAME};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)

# ==========================================
# 2. DATASET CONFIGURATION
# ==========================================

DATASETS = {
    "stg_customers": "olist_customers_dataset.csv",
    "stg_orders": "olist_orders_dataset.csv",
    "stg_products": "olist_products_dataset.csv",
    "stg_order_items": "olist_order_items_dataset.csv",
    "stg_order_payments": "olist_order_payments_dataset.csv",
    "stg_order_reviews": "olist_order_reviews_dataset.csv",
    "stg_sellers": "olist_sellers_dataset.csv",
    "stg_geolocation": "olist_geolocation_dataset.csv",
    "stg_category_translation": "product_category_name_translation.csv"
}

# ==========================================
# 3. EXTRACT DATA
# ==========================================

def extract_data():

    extracted_data = {}

    print("\n========== EXTRACT STAGE ==========")

    for table_name, filename in DATASETS.items():

        file_path = DATA_DIR / filename

        if not file_path.exists():
            raise FileNotFoundError(
                f"CSV file not found: {file_path}"
            )

        df = pd.read_csv(file_path, low_memory=False)

        extracted_data[table_name] = df

        print(
            f"{table_name}: {len(df):,} records extracted"
        )

    return extracted_data


# ==========================================
# 4. CLEAN AND TRANSFORM DATA
# ==========================================

def transform_data(extracted_data):

    transformed_data = {}

    print("\n========== TRANSFORM STAGE ==========")

    for table_name, df in extracted_data.items():

        df = df.copy()

        # Clean column names
        df.columns = df.columns.str.strip()

        # Check for duplicate column names
        if not df.columns.is_unique:
            raise ValueError(
                f"Duplicate column names in {table_name}"
            )

        # Clean text and empty values
        for column in df.select_dtypes(
            include=["object", "string"]
        ).columns:

            df[column] = df[column].map(
                lambda x: x.strip()
                if isinstance(x, str) else x
            )

            df[column] = df[column].replace("", None)

        # Convert date and timestamp columns
        date_columns = [
            column for column in df.columns
            if (
                "timestamp" in column.lower()
                or "date" in column.lower()
                or column.lower().endswith("_at")
            )
        ]

        for column in date_columns:

            df[column] = pd.to_datetime(
                df[column],
                errors="coerce"
            )

        # # Convert missing values into Python None
        # df = df.astype(object).where(
        #     pd.notnull(df), None
        # )

        transformed_data[table_name] = df

        print(f"\nCleaned: {table_name}")
        print(f"Records: {len(df):,}")
        print(
            "Missing values:",
            sum(df[column].isna().sum()
                for column in df.columns)
        )

    return transformed_data


# ==========================================
# 5. DETERMINE SQL SERVER DATA TYPES
# ==========================================

def get_sql_type(series):

    if pd.api.types.is_datetime64_any_dtype(series):
        return "DATETIME2"

    if pd.api.types.is_integer_dtype(series):
        return "BIGINT"

    if pd.api.types.is_float_dtype(series):
        return "FLOAT"

    if pd.api.types.is_bool_dtype(series):
        return "BIT"

    # Text columns
    values = series.dropna()

    if len(values) == 0:
        return "NVARCHAR(4000)"

    max_length = int(
        values.astype(str).str.len().max()
    )

    if max_length > 4000:
        return "NVARCHAR(MAX)"

    return f"NVARCHAR({max(1, max_length)})"


# ==========================================
# 6. CREATE SQL SERVER TABLE
# ==========================================

def create_table(cursor, table_name, df):

    # Only allow safe SQL identifiers
    if not re.fullmatch(r"[a-zA-Z0-9_]+", table_name):
        raise ValueError("Invalid SQL table name")

    column_definitions = []

    for column in df.columns:

        if not re.fullmatch(r"[a-zA-Z0-9_]+", column):
            raise ValueError(
                f"Invalid column name: {column}"
            )

        sql_type = get_sql_type(df[column])

        column_definitions.append(
            f"[{column}] {sql_type} NULL"
        )

    columns_sql = ",\n".join(column_definitions)

    create_query = f"""
    IF OBJECT_ID('dbo.{table_name}', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.[{table_name}] (
            {columns_sql}
        );
    END
    """

    cursor.execute(create_query)


# ==========================================
# 7. CONVERT DATA FOR SQL SERVER
# ==========================================

def convert_value(value):

    if value is None or pd.isna(value):
        return None

    if isinstance(value, pd.Timestamp):
        return value.to_pydatetime()

    # Convert NumPy scalar values to Python values
    if hasattr(value, "item"):
        return value.item()

    return value


# ==========================================
# 8. LOAD DATA INTO SQL SERVER
# ==========================================

def load_data(transformed_data):

    print("\n========== LOAD STAGE ==========")

    conn = pyodbc.connect(
        CONNECTION_STRING,
        timeout=15
    )

    cursor = conn.cursor()

    cursor.fast_executemany = True

    try:

        print("\nSQL SERVER CONNECTED SUCCESSFULLY!")

        for table_name, df in transformed_data.items():

            print(f"\nLoading table: {table_name}")

            # Create table if it does not exist
            create_table(cursor, table_name, df)

            # Clear previous staging records.
            # This prevents duplicate rows on reruns.
            cursor.execute(
                f"TRUNCATE TABLE dbo.[{table_name}]"
            )

            columns = list(df.columns)

            columns_sql = ", ".join(
                f"[{column}]" for column in columns
            )

            placeholders = ", ".join(
                "?" for _ in columns
            )

            insert_query = f"""
                INSERT INTO dbo.[{table_name}]
                ({columns_sql})
                VALUES ({placeholders})
            """

            total_loaded = 0

            # Insert in batches
            for start in range(0, len(df), BATCH_SIZE):

                batch_df = df.iloc[
                    start:start + BATCH_SIZE
                ]

                records = [
                    tuple(convert_value(value) for value in row)
                    for row in batch_df.itertuples(
                        index=False, name=None
                    )
                ]

                if records:
                    cursor.executemany(
                        insert_query,
                        records
                    )

                    total_loaded += len(records)

            # Verify loaded record count
            cursor.execute(
                f"SELECT COUNT(*) FROM dbo.[{table_name}]"
            )

            sql_count = cursor.fetchone()[0]

            if sql_count != len(df):
                raise ValueError(
                    f"Record mismatch in {table_name}: "
                    f"CSV={len(df)}, SQL={sql_count}"
                )

            # Commit this table only after verification
            conn.commit()

            print(f"Successfully loaded: {table_name}")
            print(f"CSV records: {len(df):,}")
            print(f"SQL records: {sql_count:,}")

    except Exception:
        conn.rollback()
        raise

    finally:
        cursor.close()
        conn.close()

        print("\nSQL SERVER CONNECTION CLOSED!")


# ==========================================
# 9. MASTER ETL EXECUTION
# ==========================================

if __name__ == "__main__":

    start_time = datetime.now()

    print("\n===================================")
    print("OLIST MASTER ETL PIPELINE STARTED")
    print("===================================")

    try:

        extracted_data = extract_data()

        transformed_data = transform_data(
            extracted_data
        )

        load_data(transformed_data)

        end_time = datetime.now()

        print("\n===================================")
        print("MASTER ETL COMPLETED SUCCESSFULLY!")
        print("Start time:", start_time)
        print("End time:", end_time)
        print("Duration:", end_time - start_time)
        print("===================================")

    except Exception as error:

        print("\nMASTER ETL FAILED!")
        print("Error:", repr(error))
