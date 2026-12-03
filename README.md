# Azure Retail Data Engineering | Medallion Architecture

**Azure Data Lake Storage Gen2 · Azure Synapse Analytics (Spark / PySpark) · Synapse Serverless SQL**

A retail data engineering project that ingests transaction data into Azure Data Lake Storage Gen2, transforms purchase events using the Bronze/Silver/Gold Medallion Architecture, and exposes daily revenue and purchase counts for SQL reporting.

This repository contains the original project assets and screenshots documenting the Azure Synapse implementation.

![Synapse SQL daily revenue query results](docs/screenshots/07-synapse-sql-results.webp)

---

## Business Objective

Provide retail stakeholders with a daily report containing:

- **Total Purchases:** Number of purchase event records.
- **Daily Revenue:** Sum of the purchase event `amount`.

See [Business Requirements](docs/BUSINESS_REQUIREMENTS.md) for the project scope.

---

## Architecture

```mermaid
flowchart LR
    API[External JSON / REST Source] --> Bronze[ADLS Gen2 Bronze]
    Bronze --> Spark[Azure Synapse Spark / PySpark]
    Spark --> Silver[ADLS Silver / Parquet]
    Silver --> Gold[ADLS Gold / Parquet]
    Gold --> SQL[Synapse Serverless SQL]
    SQL --> Report[SQL-based Reporting]
```

| Layer | Purpose | Implementation |
|---|---|---|
| Source | Retail transaction events | External JSON source |
| Bronze | Store raw transaction data | ADLS Gen2 `retail/bronze/` |
| Silver | Filter and clean purchase events | Synapse Spark / PySpark; Parquet |
| Gold | Aggregate revenue and purchases by date | Synapse Spark / PySpark; Parquet |
| Serving | Query daily report | Synapse Serverless SQL |

---

## Data Processing

### Bronze Layer

Stores the raw transaction data in Azure Data Lake Storage Gen2, providing the foundation for downstream transformations.

### Silver Layer

Processes transaction data using Azure Synapse Spark (PySpark):

- Filters `event_type = 'purchase'`.
- Removes records with missing `customer_id` or `amount`.
- Derives `event_date`.
- Converts `payment_method` to lowercase.
- Casts `amount` to float.
- Selects the required reporting columns.

### Gold Layer

Aggregates Silver records by `event_date` and calculates:

- `SUM(amount)` as `daily_revenue`.
- `COUNT(*)` as `total_purchases`.

The Gold layer has a grain of **one row per event_date**.

### SQL Reporting

Uses Azure Synapse Serverless SQL to query the Gold Parquet files through an external table and retrieve daily reporting metrics.

---

## Repository Structure

```text
azure-retail-data-engineering/
│
├── README.md
├── .gitignore
│
├── data/
│   └── SOURCE.md
│
├── docs/
│   ├── BUSINESS_REQUIREMENTS.md
│   ├── DATA_FLOW.md
│   ├── business_requirements_original.docx
│   │
│   └── screenshots/
│       ├── 01-storage-account.webp
│       ├── 02-retail-container.webp
│       ├── 03-bronze-layer.webp
│       ├── 04-adf-copy-pipeline.webp
│       ├── 05-silver-layer.webp
│       ├── 06-gold-layer.webp
│       ├── 07-synapse-sql-results.webp
│       └── 08-resource-groups.webp
│
├── notebooks/
│   └── retail_medallion_original.ipynb
│
└── sql/
    ├── create_external_tables_original.sql
    └── query_gold_serverless.sql
```

---

## Implementation Evidence

| Stage | Evidence |
|---|---|
| Azure Infrastructure | [Storage Account](docs/screenshots/01-storage-account.webp) · [Retail Container](docs/screenshots/02-retail-container.webp) |
| Bronze Layer | [Bronze Data](docs/screenshots/03-bronze-layer.webp) |
| Silver Transformation | [Silver Parquet](docs/screenshots/05-silver-layer.webp) |
| Gold Aggregation | [Gold Parquet](docs/screenshots/06-gold-layer.webp) |
| SQL Reporting | [Synapse SQL Results](docs/screenshots/07-synapse-sql-results.webp) |
| Azure Resources | [Resource Groups](docs/screenshots/08-resource-groups.webp) |

---

## How to Reproduce

1. Provision an ADLS Gen2-enabled storage account and an Azure Synapse workspace with Spark and Serverless SQL access.

2. Create an ADLS container named `retail` containing the following directories:

   ```text
   retail/
   ├── bronze/
   ├── silver/
   └── gold/
   ```

3. Ingest the external transaction dataset into the Bronze layer.

4. Ensure the Bronze file format and folder structure match the notebook's expected input. The original source is JSON, while the notebook uses a Parquet Bronze copy.

5. Import [the original Spark notebook](notebooks/retail_medallion_original.ipynb) into Synapse Studio and update the storage paths before running the Silver and Gold transformations.

6. After Gold files are generated, execute the [external table SQL script](sql/create_external_tables_original.sql), or use the [serverless SQL view alternative](sql/query_gold_serverless.sql). Adapt resource paths and verify credentials, data types, and database settings.

7. Query the daily revenue table:

   ```sql
   SELECT * FROM daily_revenue;
   ```

   Alternatively:

   ```sql
   SELECT * FROM dbo.vw_daily_revenue;
   ```

> **Note:** The provided screenshots demonstrate the Azure implementation and successful SQL querying. This repository does not include the original dataset, credentials, or an automated production deployment.

---

## Technical Notes and Limitations

- Silver and Gold transformations use full overwrites rather than incremental merge/update.
- `amount` and `daily_revenue` use floating-point types in the uploaded code. Decimal types are recommended for financial production workloads.
- `COUNT(*)` counts purchase events, not necessarily distinct orders.
- Explicit deduplication, reconciliation, retry/alert logic, refund handling, and recurring execution are not included.
- The original JSON source and Bronze Parquet path use different formats. Validate the ingestion configuration before assuming the source JSON was landed unchanged.
- Screenshots are illustrative evidence from the provided project. Identifiable portal account headers were masked for public sharing.

---

## Additional Documentation

- [Business Requirements](docs/BUSINESS_REQUIREMENTS.md)
- [Data Flow and Improvement Backlog](docs/DATA_FLOW.md)
- [Source Dataset Details](data/SOURCE.md)

---

**Technologies:** Azure Data Lake Storage Gen2 | Azure Synapse Analytics | Apache Spark | PySpark | Serverless SQL | Parquet | Medallion Architecture
