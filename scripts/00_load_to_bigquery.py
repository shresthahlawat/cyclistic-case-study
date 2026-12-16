"""
00_load_to_bigquery.py

Run this in Google Colab (https://colab.research.google.com).
It downloads the six monthly Divvy trip files (June to November 2026) and loads
each one into its own BigQuery table named trips_YYYYMM in the dataset below.
The merge into one table happens afterwards in sql/01_merge_and_check.sql.

Before running: replace YOUR-PROJECT-ID with your own BigQuery project ID.
"""

import os
import urllib.request
import zipfile

from google.colab import auth
from google.cloud import bigquery

PROJECT = "YOUR-PROJECT-ID"   # your BigQuery project ID
DATASET = "cyclistic"
MONTHS = ["202606", "202607", "202608", "202609", "202610", "202611"]
BASE_URL = "https://divvy-tripdata.s3.amazonaws.com"

# Sign in with the Google account that owns the BigQuery project.
auth.authenticate_user()

client = bigquery.Client(project=PROJECT)
client.create_dataset(bigquery.Dataset(f"{PROJECT}.{DATASET}"), exists_ok=True)

# Explicit schema: station IDs are text because some months store them as numbers
# and others as text, which would otherwise break the merge.
schema = [
    bigquery.SchemaField("ride_id", "STRING"),
    bigquery.SchemaField("rideable_type", "STRING"),
    bigquery.SchemaField("started_at", "TIMESTAMP"),
    bigquery.SchemaField("ended_at", "TIMESTAMP"),
    bigquery.SchemaField("start_station_name", "STRING"),
    bigquery.SchemaField("start_station_id", "STRING"),
    bigquery.SchemaField("end_station_name", "STRING"),
    bigquery.SchemaField("end_station_id", "STRING"),
    bigquery.SchemaField("start_lat", "FLOAT"),
    bigquery.SchemaField("start_lng", "FLOAT"),
    bigquery.SchemaField("end_lat", "FLOAT"),
    bigquery.SchemaField("end_lng", "FLOAT"),
    bigquery.SchemaField("member_casual", "STRING"),
]

job_config = bigquery.LoadJobConfig(
    schema=schema,
    source_format=bigquery.SourceFormat.CSV,
    skip_leading_rows=1,
    allow_quoted_newlines=True,
    write_disposition="WRITE_TRUNCATE",
)

os.makedirs("csv", exist_ok=True)

for month in MONTHS:
    zip_name = f"{month}-divvy-tripdata.zip"
    urllib.request.urlretrieve(f"{BASE_URL}/{zip_name}", zip_name)

    with zipfile.ZipFile(zip_name) as zf:
        csv_names = [
            n for n in zf.namelist()
            if n.endswith(".csv") and not n.startswith("__MACOSX")
        ]
        zf.extract(csv_names[0], "csv")

    table_id = f"{PROJECT}.{DATASET}.trips_{month}"
    with open(os.path.join("csv", csv_names[0]), "rb") as f:
        client.load_table_from_file(f, table_id, job_config=job_config).result()

    print(table_id, "->", client.get_table(table_id).num_rows, "rows loaded")
