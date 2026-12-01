# Source dataset

Original REST-hosted JSON file (external source):

https://raw.githubusercontent.com/manish040596/azure-data-engineer-projects/refs/heads/main/retail_transactions_bronze.json

The source data itself is **not bundled** here. An online fetch of this URL was not available during repository packaging, so the response and column types have not been independently verified.

The uploaded PySpark notebook reads an existing **Parquet copy in Bronze**, at:

```text
abfss://retail@pocretailv.dfs.core.windows.net/bronze/manish040596/azure-data-engineer-projects/refs/heads/main/retail_transactions_bronze.parquet
```

The uploaded screenshots show that this Bronze Parquet file was present.

To reproduce ingestion, use an Azure Data Factory Copy activity with REST/HTTP as source and ADLS as sink, check its source/sink format and paths, and validate the output schema before running the notebook. The actual ADF pipeline export was not supplied.
