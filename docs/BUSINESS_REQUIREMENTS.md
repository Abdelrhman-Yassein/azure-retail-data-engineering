# Business requirements

This transcription reflects the supplied business requirements document.

- **Industry:** Retail
- **Reporting frequency:** Daily
- **Business metrics:** Total purchases and total revenue
- **Input source:** REST API
- **Architecture:** Bronze → Silver → Gold
- **Bronze:** Ingest raw data from the REST endpoint into ADLS
- **Silver:** Filter purchases, clean transactions, and save Parquet
- **Gold:** Aggregate purchases and revenue at daily granularity
- **Consumption:** Share the daily report, or expose the Gold dataset through a SQL external table

## Terms in the uploaded implementation

`total_purchases` = count of purchase event records after Silver filtering (not necessarily distinct business orders).

`daily_revenue` = sum of `amount` across those purchase events.

Refunds, exchange rates, tax treatment, and event-level duplicates require agreed business rules before production usage.
