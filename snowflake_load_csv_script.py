import os
import pandas as pd
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas
from datetime import datetime
from dotenv import load_dotenv

load_dotenv()

conn = snowflake.connector.connect(
    user=os.getenv("SF_DW_USER"),
    password=os.getenv("SF_DW_PASSWORD"),
    account=os.getenv("SF_ACCOUNT"),
    warehouse=os.getenv("SF_WAREHOUSE"),
    database=os.getenv("SF_DATABASE"),
    schema="RAW"
)

#df = pd.read_csv("csv_files/Residential_Sales_Data_2022.csv", dtype=str)  # dtype=str keeps everything as string
df = pd.read_csv("csv_files/Official_Parcel_Universe.csv", dtype=str)  # dtype=str keeps everything as string
df["INGESTED_AT"] = datetime.utcnow().isoformat()
df.columns = [col.upper().replace(" ", "_") for col in df.columns]

write_pandas(conn, df, "PARCEL_UNIVERSE_ALL", auto_create_table=True)

print(f"Loaded {len(df)} rows.")
conn.close()