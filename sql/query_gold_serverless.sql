-- Alternative to the original external-table script.
-- Execute in a user database on Synapse serverless SQL.
-- Storage permissions are required to read the ADLS files.
-- Confirm Gold Parquet column types before using this definition.

CREATE OR ALTER VIEW dbo.vw_daily_revenue AS
SELECT event_date, daily_revenue, total_purchases
FROM OPENROWSET(
    BULK 'https://pocretailv.dfs.core.windows.net/retail/gold/*.parquet',
    FORMAT = 'PARQUET'
) WITH (
    event_date DATE,
    daily_revenue FLOAT, -- matches the original Spark notebook's FLOAT amount processing
    total_purchases BIGINT
) AS sales;
GO

SELECT event_date, daily_revenue, total_purchases
FROM dbo.vw_daily_revenue
ORDER BY event_date DESC;
