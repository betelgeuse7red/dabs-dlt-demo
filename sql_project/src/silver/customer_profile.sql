CREATE OR REFRESH STREAMING TABLE customer_profile_silver;

CREATE FLOW customer_profile_silver_flow AS
AUTO CDC INTO customer_profile_silver
FROM stream(bronze.customer_profile_bronze)
KEYS (id)
SEQUENCE BY ingestion_time
STORED AS SCD TYPE 1;