# Databricks notebook source

dbutils.widgets.text("catalog", "", "Catalog Name")
dbutils.widgets.text("schema", "", "Schema Name")

# COMMAND

catalog = dbutils.widgets.get("catalog")
schema = dbutils.widgets.get("schema")

# COMMAND

spark.sql(f'''
          CREATE or REPLACE FUNCTION {catalog}.{schema}.mask_string(val STRING)
  RETURN 
    CASE 
      WHEN is_member('admin') THEN '[REDACTED]' 
      WHEN is_member('data_users') THEN val
      ELSE '[REDACTED]' 
    END;
    ''')