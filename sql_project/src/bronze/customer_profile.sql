CREATE OR REFRESH STREAMING TABLE customer_profile_bronze (
  id int
  , first_name string
  , last_name string
  , email string
  , gender string
  , home_hospital string MASK mask_string
  , file_path string
  , file_size long
  , ingestion_time timestamp
)
COMMENT "New customer profile data incrementally ingested from Volume";

CREATE FLOW customer_profile_bronze_incr_flow AS
INSERT INTO customer_profile_bronze BY NAME
  SELECT id,first_name,last_name,email,gender,home_hospital,
    _metadata.file_path AS file_path,
    _metadata.file_size AS file_size,
    current_timestamp() AS ingestion_time
  FROM STREAM read_files(
    "s3://databricks-bronze-data/customer_profile_daily_landing/",
    format => "csv",
    inferColumnTypes => "true"
  );

-- one time backfill 2024
CREATE FLOW
  customer_profile_bronze_backfill_flow
AS INSERT INTO ONCE
  customer_profile_bronze BY NAME
SELECT id,first_name,last_name,email,gender,home_hospital,
    _metadata.file_path AS file_path,
    _metadata.file_size AS file_size,
    current_timestamp() AS ingestion_time
FROM read_files(
  "s3://databricks-bronze-data/customer_profile_hist_backfill/year=2024/",
  format => "csv",
  inferColumnTypes => true
);