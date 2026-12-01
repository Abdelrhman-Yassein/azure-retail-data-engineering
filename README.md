# Azure Retail Data Engineering | Medallion Architecture

**ADF · Azure Data Lake Storage Gen2 · Azure Synapse Spark (PySpark) · Synapse Serverless SQL**

A retail data engineering project that ingests transaction data, transforms purchase events using the Bronze/Silver/Gold pattern, and exposes daily revenue and purchase counts for SQL reporting. This repository packages the **original project assets** and the provided Azure implementation screenshots.

![Synapse SQL daily revenue query results](docs/screenshots/07-synapse-sql-results.webp)

## Business objective

Provide retail stakeholders with a daily report containing:

- **Total purchases:** number of purchase event records
- **Daily revenue:** sum of the purchase event `amount`

See [business requirements](docs/BUSINESS_REQUIREMENTS.md) for the project scope.

## Architecture

```mermaid
flowchart LR
    API[External JSON / REST source] --> ADF[Azure Data Factory]
    ADF --> Bronze[ADLS Bronze]
    Bronze --> Spark[Synapse Spark / PySpark]
    Spark --> Silver[ADLS Silver / Parquet]
    Silver --> Gold[ADLS Gold / Parquet]
    Gold --> SQL[Synapse Serverless SQL]
    SQL --> Report[SQL-based reporting]
```

| Layer | Purpose | Implementation |
|---|---|---|
| Source | Retail transaction events | External JSON at [source URL](https://raw.githubusercontent.com/manish040596/azure-data-engineer-projects/refs/heads/main/retail_transactions_bronze.json) |
| Bronze | Land raw/source data | ADLS `retail/bronze/`; notebook reads a Parquet copy |
| Silver | Filter and clean purchase events | Synapse PySpark; Parquet in `retail/silver/` |
| Gold | Aggregate revenue and purchases by date | Synapse PySpark; Parquet in `retail/gold/` |
| Serving | Query daily report | Synapse serverless SQL external table |

## Processing logic

**Silver** filters `event_type = 'purchase'`, drops missing `customer_id`/`amount`, derives `event_date`, lowercases `payment_method`, casts `amount` to float and selects reporting columns.

**Gold** groups Silver records by `event_date` and calculates `sum(amount)` as `daily_revenue` and `count(*)` as `total_purchases`. The Gold grain is **one row per event_date**.

**SQL** defines `daily_revenue` as an external table over `retail/gold/` and queries the results.

## Repository layout

```text
azure-retail-data-engineering/
├── README.md
├── .gitignore
├── data/
│   └── SOURCE.md
├── docs/
│   ├── BUSINESS_REQUIREMENTS.md
│   ├── DATA_FLOW.md
│   ├── business_requirements_original.docx
│   └── screenshots/
│       ├── 01-storage-account.webp
│       ├── 02-retail-container.webp
│       ├── 03-bronze-layer.webp
│       ├── 04-adf-copy-pipeline.webp
│       ├── 05-silver-layer.webp
│       ├── 06-gold-layer.webp
│       ├── 07-synapse-sql-results.webp
│       └── 08-resource-groups.webp
├── notebooks/
│   └── retail_medallion_original.ipynb
└── sql/
    ├── create_external_tables_original.sql
    └── query_gold_serverless.sql
```

## Screenshots

| Stage | Evidence |
|---|---|
| Azure setup | [Storage account](docs/screenshots/01-storage-account.webp) · [Container](docs/screenshots/02-retail-container.webp) |
| Ingestion | [Bronze data](docs/screenshots/03-bronze-layer.webp) · [Successful ADF Copy activity](docs/screenshots/04-adf-copy-pipeline.webp) |
| Transformations | [Silver Parquet](docs/screenshots/05-silver-layer.webp) · [Gold Parquet](docs/screenshots/06-gold-layer.webp) |
| Consumption | [Synapse SQL and sample results](docs/screenshots/07-synapse-sql-results.webp) |
| Azure resource organization | [Resource groups](docs/screenshots/08-resource-groups.webp) |

## How to reproduce

1. Provision an ADLS Gen2-enabled storage account, Azure Data Factory, and Azure Synapse workspace with Spark and serverless SQL access.
2. Create an ADLS container named `retail` containing `bronze/`, `silver/`, and `gold/` directories. Configure RBAC/ACLs.
3. Ingest the external dataset into Bronze using an ADF Copy activity. **Make sure the actual Bronze file format and folder match the notebook**; source JSON and notebook Bronze Parquet differ.
4. Import [the original Spark notebook](notebooks/retail_medallion_original.ipynb) into Synapse Studio. Edit the storage paths before running its Silver and Gold cells.
5. After Gold files exist, use the original [external table SQL script](sql/create_external_tables_original.sql), or the [serverless SQL view alternative](sql/query_gold_serverless.sql). Adapt resource paths and verify credentials, data types, and database settings.
6. Run `SELECT * FROM daily_revenue;` (external table approach) or `SELECT * FROM dbo.vw_daily_revenue;` (view approach).

> The uploaded screenshot demonstrates successful querying. This package does **not** contain the ADF pipeline export, linked-service configuration, credentials, underlying dataset or an automated production deployment. The linked source dataset was not fetched during packaging.

## Implementation notes / limitations

- The notebook performs **full overwrites** of Silver and Gold, rather than incremental merge/update.
- `amount` and `daily_revenue` use floating-point types in the uploaded code, which can introduce rounding errors; use decimal types for financial production data.
- `count(*)` counts purchase events, not necessarily distinct orders.
- Explicit deduplication, reconciliation, retry/alert logic, refund handling, and a recurring trigger are not supplied.
- The JSON source URL and Bronze Parquet path are different formats. Validate ingestion configuration before claiming that JSON has been landed unchanged.
- Screenshots are illustrative evidence from the provided project; identifiable portal account headers were masked for public sharing.

See [data flow and improvement backlog](docs/DATA_FLOW.md) and [source dataset details](data/SOURCE.md).
