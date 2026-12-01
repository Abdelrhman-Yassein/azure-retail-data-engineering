# Data flow and source alignment

```mermaid
flowchart TD
  A[External JSON endpoint] -->|ADF Copy activity - demonstrated successful| B[ADLS retail/bronze]
  B -->|Synapse Spark notebook| C[ADLS retail/silver - Parquet]
  C -->|Daily aggregation in Spark| D[ADLS retail/gold - Parquet]
  D -->|Synapse serverless SQL external table| E[daily_revenue SQL query]
  E --> F[Retail reporting consumers]
```

## Important implementation details

- `retail` is the ADLS **container**, while `bronze`, `silver`, `gold` and `synapse` are directories in it.
- Storage account shown in the project: `pocretailv`.
- The original notebook reads a Parquet file in Bronze, despite the original public URL ending in `.json`. This could be caused by ingestion settings; the actual ADF pipeline JSON was not provided.
- Silver keeps `event_id`, `customer_id`, `event_date`, `product_id`, `product_category`, `payment_method`, `amount`, `location`.
- Gold groups by `event_date` and computes `daily_revenue` and `total_purchases`.
- The original SQL script targets the serverless SQL external table named `daily_revenue`.
- Screenshots show a successful Copy activity and a successful SQL SELECT, but do not establish a production schedule, CI/CD deployment, error handling, or daily automation.

## Suggested next steps

1. Export the ADF pipeline and linked-service *templates* without credentials, then add the safe JSON to `adf/`.
2. Parameterize paths and credentials instead of hardcoding resource names.
3. Validate source schema and sample records; test duplicate event IDs, bad amounts and late data.
4. Implement idempotent incremental loads and monitoring.
5. Use fixed-precision decimals for monetary values if the source supports them.
