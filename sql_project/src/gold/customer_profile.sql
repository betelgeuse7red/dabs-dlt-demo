-- Databricks notebook source
-- Step 1: Create the target dimension table if it doesn't exist
CREATE TABLE IF NOT EXISTS gold.dim_customer_profile (
    customer_sk BIGINT GENERATED ALWAYS AS IDENTITY,  -- surrogate key
    id INT,                                           -- business/natural key
    first_name STRING,
    last_name STRING,
    email STRING,
    gender STRING,
    home_hospital STRING,
    ingestion_time TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    is_active BOOLEAN
)
USING DELTA
TBLPROPERTIES (
  'delta.autoOptimize.optimizeWrite' = true,
  'delta.autoOptimize.autoCompact' = true
);


-- COMMAND ----------

-- Step 2: Perform SCD Type 1 merge (upsert)
MERGE INTO gold.dim_customer_profile AS target
USING (
    SELECT
        id,
        first_name,
        last_name,
        email,
        gender,
        home_hospital,
        ingestion_time,
        current_timestamp() AS merge_time
        FROM silver.customer_profile_silver
) AS source
ON target.id = source.id

WHEN MATCHED THEN
    UPDATE SET
        target.first_name     = source.first_name,
        target.last_name      = source.last_name,
        target.email          = source.email,
        target.gender         = source.gender,
        target.home_hospital  = source.home_hospital,
        target.ingestion_time = source.ingestion_time,
        target.updated_at     = source.merge_time,
        target.is_active      = true

WHEN NOT MATCHED THEN
    INSERT (
        id,
        first_name,
        last_name,
        email,
        gender,
        home_hospital,
        ingestion_time,
        created_at,
        updated_at,
        is_active
    )
    VALUES (
        source.id,
        source.first_name,
        source.last_name,
        source.email,
        source.gender,
        source.home_hospital,
        source.ingestion_time,
        source.merge_time,
        source.merge_time,
        true
    );